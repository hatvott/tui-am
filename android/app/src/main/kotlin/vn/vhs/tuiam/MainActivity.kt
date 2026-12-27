package vn.vhs.tuiam

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Cầu nối đọc thông báo chỉ có trong bản `full` (-Pnotif=true); bản `core` không có lớp này.
        try {
            Class.forName("vn.vhs.tuiam.NotifBridge")
                .getMethod("register", FlutterEngine::class.java, android.content.Context::class.java)
                .invoke(null, flutterEngine, applicationContext)
        } catch (e: ClassNotFoundException) {
            // bản core
        }
    }
}
