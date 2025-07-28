package com.aarudam.provider

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "com.aarudam.provider/deeplink"

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleDeepLink(intent)
    }
    private fun handleDeepLink(intent: Intent) {
        if (Intent.ACTION_VIEW == intent.action) {
            val uri: Uri? = intent.data
            android.util.Log.d("DeepLink", "Intent received: $intent")
            uri?.let {
                val scheme = it.scheme
                val host = it.host
                val path = it.path
                val code = it.getQueryParameter("code")

                android.util.Log.d("DeepLink", "Scheme: $scheme, Host: $host, Path: $path, Code: $code")

                if (scheme == "msauth" && host == "com.aarudam.provider") {
                    flutterEngine?.dartExecutor?.binaryMessenger?.let { messenger ->
                        MethodChannel(messenger, CHANNEL).invokeMethod("onDeepLink", code)
                    }
                }
            }
        }
    }
}
//package com.aarudam.provider
//
//import android.content.Intent
//import android.net.Uri
//import io.flutter.embedding.android.FlutterActivity
//import io.flutter.plugin.common.MethodChannel
//import android.util.Log
//
//class MainActivity : FlutterActivity() {
//
//    private val CHANNEL = "com.aarudam.provider/deeplink"
//
//    override fun onNewIntent(intent: Intent) {
//        super.onNewIntent(intent)
//        handleDeepLink(intent)
//    }
//
//    override fun onStart() {
//        super.onStart()
//        // If the app was not running and is started via a deep link
//        intent?.let {
//            handleDeepLink(it)
//        }
//    }
//
//    private fun handleDeepLink(intent: Intent) {
//        if (Intent.ACTION_VIEW == intent.action) {
//            val uri: Uri? = intent.data
//            Log.d("DeepLink", "Intent received: $intent")
//
//            uri?.let {
//                val scheme = it.scheme
//                val host = it.host
//                val path = it.path
//                val code = it.getQueryParameter("code") // Fetch the 'code' from the URI if available
//
//                Log.d("DeepLink", "Scheme: $scheme, Host: $host, Path: $path, Code: $code")
//
//                // Verify that the scheme, host, and path match the expected values
//                if (scheme == "msauth" && host == "com.aarudam.provider" && path == "/auth") {
//                    flutterEngine?.dartExecutor?.binaryMessenger?.let { messenger ->
//                        Log.d("DeepLink", "Deep link is valid and will be sent to Flutter.")
//                        // Send the 'code' to Flutter using the MethodChannel
//                        MethodChannel(messenger, CHANNEL).invokeMethod("onDeepLink", code)
//                    }
//                } else {
//                    Log.d("DeepLink", "Invalid deep link URI, not matching the expected structure.")
//                }
//            } ?: run {
//                Log.d("DeepLink", "No data received in the intent.")
//            }
//        }
//    }
//}
