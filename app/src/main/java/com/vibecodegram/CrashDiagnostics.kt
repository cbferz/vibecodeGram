package com.vibecodegram

import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.BugReport
import androidx.compose.material.icons.filled.Share
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import java.io.File
import java.util.Date

private const val DIAGNOSTICS_FILE = "vibecodegram-diagnostics.log"
private const val CRASH_FILE = "vibecodegram-crash.txt"

internal fun recordDiagnosticEvent(context: Context, event: String, details: String = "") {
    runCatching {
        val file = File(context.filesDir, DIAGNOSTICS_FILE)
        if (file.exists() && file.length() > 96 * 1024) {
            val tail = file.readText().takeLast(48 * 1024)
            file.writeText(tail)
        }
        file.appendText("${Date()} | ${event.take(80)} | ${details.replace('\n', ' ').take(1200)}\n")
    }
}

@Composable
internal fun CrashDiagnosticsPanel(surface: Color, secondary: Color, accent: Color) {
    val context = LocalContext.current
    val message = remember { mutableStateOf<String?>(null) }
    val hasCrash = File(context.filesDir, CRASH_FILE).exists()
    val hasEvents = File(context.filesDir, DIAGNOSTICS_FILE).exists()
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(18.dp),
        colors = CardDefaults.cardColors(containerColor = surface.copy(alpha = .92f))
    ) {
        Column(
            modifier = Modifier.fillMaxWidth().padding(14.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            androidx.compose.foundation.layout.Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                Icon(Icons.Default.BugReport, contentDescription = null, tint = accent)
                Text("Диагностика приложения", color = Color.White, fontWeight = FontWeight.Bold, modifier = Modifier.padding(start = 8.dp))
            }
            Text(
                if (hasCrash || hasEvents) "Есть диагностические данные. Их можно отправить для поиска причины сбоя."
                else "Журнал пока пуст. Ошибки воспроизведения будут записываться автоматически.",
                color = secondary,
                fontSize = 11.sp
            )
            Button(
                onClick = {
                    val report = buildString {
                        appendLine("vibecodeGram — диагностический отчёт")
                        appendLine("Дата: ${Date()}")
                        appendLine("Устройство: ${Build.MANUFACTURER} ${Build.MODEL}")
                        appendLine("Android API: ${Build.VERSION.SDK_INT}")
                        appendLine("Версия: ${BuildConfig.VERSION_NAME} (${BuildConfig.VERSION_CODE})")
                        appendLine()
                        val crash = File(context.filesDir, CRASH_FILE)
                        if (crash.exists()) {
                            appendLine("=== ПОСЛЕДНИЙ АВАРИЙНЫЙ СБОЙ ===")
                            appendLine(crash.readText().takeLast(60_000))
                            appendLine()
                        }
                        val events = File(context.filesDir, DIAGNOSTICS_FILE)
                        if (events.exists()) {
                            appendLine("=== СОБЫТИЯ И ОШИБКИ ВИДЕО ===")
                            appendLine(events.readText().takeLast(60_000))
                        }
                        if (!crash.exists() && !events.exists()) appendLine("Сохранённых ошибок пока нет.")
                    }
                    val intent = Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(Intent.EXTRA_SUBJECT, "vibecodeGram — отчёт диагностики")
                        putExtra(Intent.EXTRA_TEXT, report)
                    }
                    runCatching {
                        context.startActivity(Intent.createChooser(intent, "Поделиться отчётом"))
                        message.value = "Выбери приложение, через которое отправить отчёт."
                    }.onFailure { message.value = "Не удалось открыть отправку отчёта: ${it.message}" }
                },
                modifier = Modifier.fillMaxWidth()
            ) {
                Icon(Icons.Default.Share, contentDescription = null)
                Text("  Сформировать и отправить отчёт")
            }
            message.value?.let { Text(it, color = theme.secondary, fontSize = 11.sp) }
            Text("Отчёт не отправляется автоматически. Перед отправкой его можно проверить.", color = theme.secondary, fontSize = 10.sp)
        }
    }
}
