package com.mmemmo.careness

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterShellArgs

class MainActivity: FlutterActivity() {
    override fun getFlutterShellArgs(): FlutterShellArgs {
        val args = super.getFlutterShellArgs()
        if (android.os.Build.VERSION.SDK_INT < 29) {
            args.add("--no-enable-impeller")
        } else {
            args.add("--enable-impeller")
        }
        return args
    }
}
