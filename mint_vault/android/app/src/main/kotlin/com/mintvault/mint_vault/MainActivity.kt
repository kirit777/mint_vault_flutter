package com.mintvault.mint_vault

import android.content.Context
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val CHANNEL = "com.mintvault/widgets"
        private const val PREFS_NAME = "mintvault_widget_prefs"
        private const val KEY_PAYLOAD = "widget_payload"
    }

    private var widgetChannel: MethodChannel? = null
    private var pendingWidgetAction: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        extractAction(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val action = extractAction(intent)
        if (action != null) {
            widgetChannel?.invokeMethod("onWidgetAction", action)
        }
    }

    private fun extractAction(intent: Intent?): String? {
        val action = intent?.getStringExtra("widget_action")
        if (!action.isNullOrEmpty()) {
            pendingWidgetAction = action
            intent.removeExtra("widget_action")
            return action
        }
        return null
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        widgetChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        widgetChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "updateWidgets" -> {
                    val payload = call.arguments as? String
                    if (payload != null) {
                        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                            .edit()
                            .putString(KEY_PAYLOAD, payload)
                            .apply()
                        QuickAddWidgetProvider.updateAll(applicationContext)
                        RecentExpensesWidgetProvider.updateAll(applicationContext)
                    }
                    result.success(true)
                }
                "getInitialWidgetAction" -> {
                    val action = pendingWidgetAction
                    pendingWidgetAction = null
                    result.success(action)
                }
                else -> result.notImplemented()
            }
        }
    }
}
