package com.resumeiq.resume_iq

import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        Log.i("ResumeIQ", "MainActivity.onCreate")
        try {
            super.onCreate(savedInstanceState)
            Log.i("ResumeIQ", "MainActivity created successfully")
        } catch (error: Throwable) {
            Log.e("ResumeIQ", "MainActivity failed during creation", error)
            throw error
        }
    }

    override fun onStart() {
        super.onStart()
        Log.i("ResumeIQ", "MainActivity.onStart")
    }

    override fun onResume() {
        super.onResume()
        Log.i("ResumeIQ", "MainActivity.onResume")
    }
}
