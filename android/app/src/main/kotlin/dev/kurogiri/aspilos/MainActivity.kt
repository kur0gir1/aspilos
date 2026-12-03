package dev.kurogiri.aspilos

import android.app.GameManager
import android.app.GameState
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import android.view.Display
import android.view.WindowManager
import androidx.core.content.FileProvider
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val UPDATER_CHANNEL = "dev.kurogiri.aspilos/updater"
        private const val ANDROID_GAME_CHANNEL = "dev.kurogiri.aspilos/android_game"
    }

    private var androidGameChannel: MethodChannel? = null
    private var thermalListener: Any? = null
    private var lastAppliedGameMode: String? = null
    private var lastAppliedThrottled: Boolean? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        configureEdgeToEdgeWindow()
        registerThermalListener()
    }

    override fun onResume() {
        super.onResume()
        val profile = readPerformanceProfile()
        applyWindowRefreshRate(
            gameMode = profile["gameMode"] as String,
            isThermallyThrottled = profile["isThermallyThrottled"] as Boolean,
        )
        notifyPerformanceProfileChanged(profile)
    }

    override fun onDestroy() {
        unregisterThermalListener()
        androidGameChannel = null
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, UPDATER_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "installApk" -> {
                    val filePath = call.argument<String>("filePath")
                    if (filePath.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "Missing filePath.", null)
                        return@setMethodCallHandler
                    }
                    handleInstallApk(filePath, result)
                }
                else -> result.notImplemented()
            }
        }

        androidGameChannel = MethodChannel(messenger, ANDROID_GAME_CHANNEL).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "getPerformanceProfile" -> {
                        val profile = readPerformanceProfile()
                        applyWindowRefreshRate(
                            gameMode = profile["gameMode"] as String,
                            isThermallyThrottled = profile["isThermallyThrottled"] as Boolean,
                        )
                        result.success(profile)
                    }
                    "setGameState" -> {
                        val isLoading = call.argument<Boolean>("isLoading") ?: false
                        val mode = call.argument<String>("mode") ?: "none"
                        applyGameState(isLoading = isLoading, mode = mode)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun configureEdgeToEdgeWindow() {
        WindowCompat.setDecorFitsSystemWindows(window, false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            window.attributes = window.attributes.apply {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }
    }

    private fun readGameMode(): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return "unsupported"
        }
        val gameManager = getSystemService(GameManager::class.java) ?: return "unsupported"
        return when (gameManager.gameMode) {
            GameManager.GAME_MODE_STANDARD -> "standard"
            GameManager.GAME_MODE_PERFORMANCE -> "performance"
            GameManager.GAME_MODE_BATTERY -> "battery"
            else -> "unsupported"
        }
    }

    private fun readThermalStatus(): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return 0
        }
        val powerManager = getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return 0
        return powerManager.currentThermalStatus
    }

    private fun isThermallyThrottled(status: Int): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return false
        }
        return status >= PowerManager.THERMAL_STATUS_MODERATE
    }

    private fun readPerformanceProfile(): Map<String, Any> {
        val gameMode = readGameMode()
        val thermalStatus = readThermalStatus()
        return mapOf(
            "gameMode" to gameMode,
            "thermalStatus" to thermalStatus,
            "isThermallyThrottled" to isThermallyThrottled(thermalStatus),
        )
    }

    private fun applyGameState(isLoading: Boolean, mode: String) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return
        }
        val gameManager = getSystemService(GameManager::class.java) ?: return
        val nativeMode = when (mode) {
            "gameplay_interruptible" -> GameState.MODE_GAMEPLAY_INTERRUPTIBLE
            "gameplay_uninterruptible" -> GameState.MODE_GAMEPLAY_UNINTERRUPTIBLE
            "content" -> GameState.MODE_CONTENT
            else -> GameState.MODE_NONE
        }
        try {
            gameManager.setGameState(GameState(isLoading, nativeMode))
        } catch (_: Exception) {
            // Ignore OEM/ROM-specific GameManager failures safely.
        }
    }

    private fun registerThermalListener() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return
        }
        val powerManager = getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return
        val listener = PowerManager.OnThermalStatusChangedListener { status ->
            runOnUiThread {
                val gameMode = readGameMode()
                val throttled = isThermallyThrottled(status)
                applyWindowRefreshRate(gameMode = gameMode, isThermallyThrottled = throttled)
                notifyPerformanceProfileChanged(
                    mapOf(
                        "gameMode" to gameMode,
                        "thermalStatus" to status,
                        "isThermallyThrottled" to throttled,
                    ),
                )
            }
        }
        thermalListener = listener
        try {
            powerManager.addThermalStatusListener(listener)
        } catch (_: Exception) {
            thermalListener = null
        }
    }

    private fun unregisterThermalListener() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return
        }
        val listener = thermalListener as? PowerManager.OnThermalStatusChangedListener ?: return
        val powerManager = getSystemService(Context.POWER_SERVICE) as? PowerManager
        try {
            powerManager?.removeThermalStatusListener(listener)
        } catch (_: Exception) {
            // Safe cleanup.
        }
        thermalListener = null
    }

    private fun notifyPerformanceProfileChanged(profile: Map<String, Any>) {
        androidGameChannel?.invokeMethod("onPerformanceProfileChanged", profile)
    }

    @Suppress("DEPRECATION")
    private fun activeDisplay(): Display? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            display
        } else {
            windowManager.defaultDisplay
        }
    }

    private fun applyWindowRefreshRate(gameMode: String, isThermallyThrottled: Boolean) {
        if (lastAppliedGameMode == gameMode && lastAppliedThrottled == isThermallyThrottled) {
            return
        }
        lastAppliedGameMode = gameMode
        lastAppliedThrottled = isThermallyThrottled

        val currentDisplay = activeDisplay() ?: return
        val currentMode = currentDisplay.mode
        val sameResModes = currentDisplay.supportedModes.filter {
            it.physicalWidth == currentMode.physicalWidth &&
                it.physicalHeight == currentMode.physicalHeight
        }

        val attrs = window.attributes
        when {
            isThermallyThrottled || gameMode == "battery" -> {
                val lowMode = sameResModes
                    .filter { it.refreshRate >= 29.5f }
                    .minByOrNull { it.refreshRate }
                attrs.preferredDisplayModeId = lowMode?.modeId ?: 0
                attrs.preferredRefreshRate = lowMode?.refreshRate ?: 30f
            }
            gameMode == "performance" -> {
                val highMode = sameResModes.maxByOrNull { it.refreshRate }
                attrs.preferredDisplayModeId = highMode?.modeId ?: 0
                attrs.preferredRefreshRate = highMode?.refreshRate ?: 0f
            }
            else -> {
                attrs.preferredDisplayModeId = 0
                attrs.preferredRefreshRate = 0f
            }
        }
        window.attributes = attrs
    }

    private fun handleInstallApk(filePath: String, result: MethodChannel.Result) {
        val updatesDir = File(cacheDir, "updates").canonicalFile
        val apkFile = File(filePath).canonicalFile
        val isInsideUpdatesDir = apkFile.path.startsWith(updatesDir.path + File.separator)
        if (!isInsideUpdatesDir || !apkFile.exists() || !apkFile.isFile) {
            result.error("INVALID_FILE", "APK file not found in app update cache.", null)
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !packageManager.canRequestPackageInstalls()
        ) {
            val settingsIntent = Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:$packageName"),
            ).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(settingsIntent)
            result.success("permission_required")
            return
        }

        try {
            val apkUri = FileProvider.getUriForFile(
                this,
                "$packageName.fileprovider",
                apkFile,
            )
            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(apkUri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(installIntent)
            result.success("launched")
        } catch (e: Exception) {
            result.error("INSTALL_FAILED", e.message ?: "Failed to launch installer.", null)
        }
    }
}
