package br.net.convertix.dinix

import android.app.DatePickerDialog
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar
import java.util.Locale

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app_dinix/native_ui")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "showDatePicker" -> mostrarSeletorData(call, result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun mostrarSeletorData(call: MethodCall, result: MethodChannel.Result) {
        val inicial = dataDoArgumento(call, "initial")
        val primeira = dataDoArgumento(call, "first")
        val ultima = dataDoArgumento(call, "last")
        if (inicial == null || primeira == null || ultima == null) {
            result.error("bad_args", "Datas inválidas", null)
            return
        }

        // Sem o tema explícito, o dialog herda o tema antigo da Activity.
        val tema = if (call.argument<Boolean>("dark") == true) {
            android.R.style.Theme_DeviceDefault_Dialog
        } else {
            android.R.style.Theme_DeviceDefault_Light_Dialog
        }

        var respondido = false
        val dialog = DatePickerDialog(
            this,
            tema,
            { _, ano, mes, dia ->
                respondido = true
                result.success(String.format(Locale.US, "%04d-%02d-%02d", ano, mes + 1, dia))
            },
            inicial.get(Calendar.YEAR),
            inicial.get(Calendar.MONTH),
            inicial.get(Calendar.DAY_OF_MONTH),
        )
        dialog.datePicker.minDate = primeira.timeInMillis
        dialog.datePicker.maxDate = ultima.timeInMillis
        // O dismiss também vem depois do OK; só sem resposta é um cancelamento.
        dialog.setOnDismissListener {
            if (!respondido) {
                respondido = true
                result.success(null)
            }
        }
        dialog.show()
    }

    /** Lê uma data no formato yyyy-MM-dd. */
    private fun dataDoArgumento(call: MethodCall, nome: String): Calendar? {
        val partes = call.argument<String>(nome)?.split("-") ?: return null
        if (partes.size != 3) return null
        val ano = partes[0].toIntOrNull() ?: return null
        val mes = partes[1].toIntOrNull() ?: return null
        val dia = partes[2].toIntOrNull() ?: return null
        return Calendar.getInstance().apply {
            clear()
            set(ano, mes - 1, dia)
        }
    }
}
