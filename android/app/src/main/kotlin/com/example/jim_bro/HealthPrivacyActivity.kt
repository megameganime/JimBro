package com.example.jim_bro

import android.app.Activity
import android.os.Bundle
import android.widget.TextView

/** Tells what JimBro does with the data. Health Connect opens it when it asks for permission. */
class HealthPrivacyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setTitle(R.string.health_privacy_title)
        val space = (24 * resources.displayMetrics.density).toInt()
        setContentView(TextView(this).apply {
            setText(R.string.health_privacy)
            setPadding(space, space / 3, space, space)
        })
    }
}
