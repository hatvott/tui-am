package vn.vhs.tuiam

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import org.json.JSONArray
import org.json.JSONObject
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/** Hàng chờ thông báo, mã hoá AES-GCM bằng khoá Keystore, giữ tối đa 72 giờ (YC-11). */
object NotifStore {
    private const val ALIAS = "tuiam_notif_key"
    private const val RETENTION_MS = 72L * 3600 * 1000
    private fun prefs(c: Context) = c.getSharedPreferences("tuiam_notif", Context.MODE_PRIVATE)

    private fun key(): SecretKey {
        val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (ks.getKey(ALIAS, null) as? SecretKey)?.let { return it }
        val g = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        g.init(
            KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .build()
        )
        return g.generateKey()
    }

    private fun enc(s: String): String {
        val c = Cipher.getInstance("AES/GCM/NoPadding").apply { init(Cipher.ENCRYPT_MODE, key()) }
        return Base64.encodeToString(c.iv + c.doFinal(s.toByteArray()), Base64.NO_WRAP)
    }

    private fun dec(s: String): String {
        val b = Base64.decode(s, Base64.NO_WRAP)
        val c = Cipher.getInstance("AES/GCM/NoPadding")
            .apply { init(Cipher.DECRYPT_MODE, key(), GCMParameterSpec(128, b, 0, 12)) }
        return String(c.doFinal(b, 12, b.size - 12))
    }

    fun setConfig(c: Context, enabled: Boolean, pkgs: Set<String>) {
        prefs(c).edit().putBoolean("enabled", enabled).putStringSet("pkgs", pkgs).apply()
        if (!enabled) prefs(c).edit().remove("queue").apply() // rút đồng ý: xoá hàng chờ
    }

    fun allowed(c: Context, pkg: String): Boolean {
        val p = prefs(c)
        return p.getBoolean("enabled", false) && (p.getStringSet("pkgs", emptySet())?.contains(pkg) == true)
    }

    @Synchronized
    fun push(c: Context, pkg: String, text: String, at: Long) {
        val arr = live(c)
        arr.put(enc(JSONObject().put("pkg", pkg).put("text", text).put("at", at).toString()))
        prefs(c).edit().putString("queue", arr.toString()).apply()
    }

    /** Lấy và xoá toàn bộ mục còn hạn; mục quá 72 giờ bị bỏ. */
    @Synchronized
    fun drain(c: Context): List<Map<String, Any>> {
        val out = mutableListOf<Map<String, Any>>()
        val arr = live(c)
        for (i in 0 until arr.length()) {
            val o = JSONObject(dec(arr.getString(i)))
            out.add(mapOf("pkg" to o.getString("pkg"), "text" to o.getString("text"), "at" to o.getLong("at")))
        }
        prefs(c).edit().remove("queue").apply()
        return out
    }

    private fun live(c: Context): JSONArray {
        val src = JSONArray(prefs(c).getString("queue", "[]"))
        val now = System.currentTimeMillis()
        val kept = JSONArray()
        for (i in 0 until src.length()) {
            val ok = try { now - JSONObject(dec(src.getString(i))).getLong("at") <= RETENTION_MS } catch (e: Exception) { false }
            if (ok) kept.put(src.getString(i))
        }
        return kept
    }
}
