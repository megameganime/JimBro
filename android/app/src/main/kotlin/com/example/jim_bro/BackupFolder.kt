package com.example.jim_bro

import android.content.ContentResolver
import android.content.Intent
import android.net.Uri
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

/** Files in a folder the user chose once. Android only gives access to it through the system. */
class BackupFolder(private val resolver: ContentResolver) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val folder = Uri.parse(call.argument<String>("folder"))
        try {
            when (call.method) {
                "name" -> result.success(name(folder))
                "list" -> result.success(files(folder).keys.toList())
                "write" -> {
                    write(folder, call.argument<String>("name")!!, call.argument<ByteArray>("bytes")!!)
                    result.success(null)
                }
                "delete" -> {
                    files(folder)[call.argument<String>("name")!!]?.let { DocumentsContract.deleteDocument(resolver, it) }
                    result.success(null)
                }
                "leave" -> {
                    resolver.releasePersistableUriPermission(
                        folder,
                        Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION,
                    )
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            // the folder may be gone, or its app doesn't answer
            result.error("folder", error.toString(), null)
        }
    }

    private fun document(folder: Uri) =
        DocumentsContract.buildDocumentUriUsingTree(folder, DocumentsContract.getTreeDocumentId(folder))

    private fun name(folder: Uri): String? =
        resolver.query(document(folder), arrayOf(Document.COLUMN_DISPLAY_NAME), null, null, null)?.use {
            if (it.moveToFirst()) it.getString(0) else null
        }

    private fun files(folder: Uri): Map<String, Uri> {
        val children = DocumentsContract.buildChildDocumentsUriUsingTree(folder, DocumentsContract.getTreeDocumentId(folder))
        val columns = arrayOf(Document.COLUMN_DISPLAY_NAME, Document.COLUMN_DOCUMENT_ID, Document.COLUMN_MIME_TYPE)
        val cursor = resolver.query(children, columns, null, null, null) ?: throw IOException("No answer from the folder")
        return cursor.use {
            buildMap {
                while (it.moveToNext()) {
                    if (it.getString(2) == Document.MIME_TYPE_DIR) continue
                    put(it.getString(0), DocumentsContract.buildDocumentUriUsingTree(folder, it.getString(1)))
                }
            }
        }
    }

    private fun write(folder: Uri, name: String, bytes: ByteArray) {
        val existing = files(folder)[name]
        val file = existing
            ?: DocumentsContract.createDocument(resolver, document(folder), "application/json", name)
            ?: throw IOException("No file created")
        try {
            val stream = resolver.openOutputStream(file, "wt") ?: throw IOException("File not opened")
            stream.use { it.write(bytes) }
        } catch (error: Exception) {
            // half a file is worth nothing
            if (existing == null) runCatching { DocumentsContract.deleteDocument(resolver, file) }
            throw error
        }
    }
}
