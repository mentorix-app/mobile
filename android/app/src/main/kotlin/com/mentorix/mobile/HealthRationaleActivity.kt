package com.mentorix.mobile

import android.app.Activity
import android.app.AlertDialog
import android.os.Bundle

/** Объяснение, зачем приложению данные Health Connect. Без Flutter: открывается
 * системой и до входа в аккаунт. */
class HealthRationaleActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        AlertDialog.Builder(this)
            .setTitle(R.string.health_rationale_title)
            .setMessage(R.string.health_rationale_message)
            .setPositiveButton(android.R.string.ok) { _, _ -> finish() }
            .setOnCancelListener { finish() }
            .show()
    }
}
