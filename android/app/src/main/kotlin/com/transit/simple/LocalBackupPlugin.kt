package com.transit.simple

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract
import android.util.AtomicFile
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.security.MessageDigest
import java.util.UUID
import java.util.concurrent.Executors

/** Local device storage only. Does not contain an HTTP client or database API. */
class LocalBackupPlugin(private val activity: MainActivity, messenger: io.flutter.plugin.common.BinaryMessenger) {
    private val preferences = activity.getSharedPreferences("local_backup_destination", Activity.MODE_PRIVATE)
    private val worker = Executors.newSingleThreadExecutor()
    private var picker: MethodChannel.Result? = null
    private var saving = false
    private val channel = MethodChannel(messenger, "com.transit.simple/local_backup")
    private val resolver get() = activity.contentResolver
    private val readWrite = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION

    init { channel.setMethodCallHandler { call, result -> handle(call, result) } }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "installationId" -> {
                try {
                    val marker = File(activity.noBackupFilesDir, "auth-installation-v1")
                    val atomic = AtomicFile(marker)
                    val existing = try { String(atomic.readFully(), Charsets.UTF_8).let { UUID.fromString(it).toString() } } catch (_: Exception) { null }
                    val id = existing ?: UUID.randomUUID().toString().also { fresh ->
                        val out = atomic.startWrite()
                        try {
                            out.write(fresh.toByteArray(Charsets.UTF_8))
                            atomic.finishWrite(out)
                        } catch (error: Exception) {
                            atomic.failWrite(out)
                            throw error
                        }
                    }
                    result.success(id)
                } catch (_: Exception) { result.error("installation", "Device session storage unavailable", null) }
            }
            "destination" -> result.success(destination())
            "chooseDestination" -> {
                if (picker != null || saving) { result.error("busy", "Backup already active", null); return }
                picker = result
                try {
                    activity.startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
                        addFlags(readWrite or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION or Intent.FLAG_GRANT_PREFIX_URI_PERMISSION)
                    }, REQUEST)
                } catch (_: Exception) { picker = null; result.error("permission", "Folder selection unavailable", null) }
            }
            "save" -> {
                if (saving || picker != null) { result.error("busy", "Backup already active", null); return }
                val bytes = call.argument<ByteArray>("bytes")
                val name = call.argument<String>("filename")
                if (bytes == null || bytes.size > 80 * 1024 * 1024 || name == null ||
                    !Regex("transit-simple-[0-9TZ-]+-[a-f0-9-]+\\.transitsimplebackup").matches(name)) {
                    result.error("failed", "Invalid backup file", null); return
                }
                saving = true
                worker.execute {
                    try {
                        val saved = save(bytes, name)
                        activity.runOnUiThread { result.success(saved) }
                    } catch (_: SecurityException) {
                        activity.runOnUiThread { result.error("permission", "Choose the folder again", null) }
                    } catch (_: Exception) {
                        activity.runOnUiThread { result.error("write", "Could not persist and verify backup; check free space and folder access", null) }
                    } finally {
                        bytes.fill(0)
                        activity.runOnUiThread { saving = false }
                    }
                }
            }
            "locate" -> {
                try {
                    val tree = Uri.parse(preferences.getString("tree", null) ?: error("missing"))
                    activity.startActivity(Intent(Intent.ACTION_VIEW).apply {
                        setDataAndType(preferences.getString("folder", null)?.let { Uri.parse(it) } ?: document(tree), DocumentsContract.Document.MIME_TYPE_DIR)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    })
                    result.success(null)
                } catch (_: Exception) { result.error("open", "Open the displayed folder using Files", null) }
            }
            else -> result.notImplemented()
        }
    }

    fun onActivityResult(request: Int, code: Int, data: Intent?): Boolean {
        if (request != REQUEST) return false
        val pending = picker ?: return true
        picker = null
        if (code != Activity.RESULT_OK || data?.data == null) { pending.success(null); return true }
        try {
            val tree = data.data!!
            // Cloud providers can upload on write. Restrict the offline feature
            // to Android's local shared-storage provider (including SD cards).
            require(tree.authority == "com.android.externalstorage.documents")
            resolver.takePersistableUriPermission(tree, data.flags and readWrite)
            val previous = preferences.getString("tree", null)
            preferences.edit().putString("tree", tree.toString()).remove("folder").commit()
            if (previous != null && previous != tree.toString()) {
                try { resolver.releasePersistableUriPermission(Uri.parse(previous), readWrite) } catch (_: Exception) {}
            }
            pending.success(destination() ?: error("unavailable"))
        } catch (_: Exception) { pending.error("permission", "Choose a local device or SD-card folder", null) }
        return true
    }

    private fun document(tree: Uri) = DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))
    private fun destination(): Map<String, String>? {
        val value = preferences.getString("tree", null) ?: return null
        val tree = Uri.parse(value)
        if (!resolver.persistedUriPermissions.any { it.uri == tree && it.isWritePermission && it.isReadPermission }) return null
        return try {
            resolver.query(document(tree), arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME), null, null, null)?.use {
                if (!it.moveToFirst()) return null
                mapOf("uri" to value, "label" to "${it.getString(0)}/Transit Simple/پشتیبان‌گیری/")
            }
        } catch (_: Exception) { null }
    }

    private fun child(tree: Uri, parent: Uri, name: String): Uri {
        val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, DocumentsContract.getDocumentId(parent))
        resolver.query(children, arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME, DocumentsContract.Document.COLUMN_MIME_TYPE), null, null, null)?.use { cursor ->
            while (cursor.moveToNext()) {
                if (cursor.getString(1) == name) {
                    require(cursor.getString(2) == DocumentsContract.Document.MIME_TYPE_DIR)
                    return DocumentsContract.buildDocumentUriUsingTree(tree, cursor.getString(0))
                }
            }
        }
        return DocumentsContract.createDocument(resolver, parent, DocumentsContract.Document.MIME_TYPE_DIR, name) ?: error("folder")
    }

    private fun save(bytes: ByteArray, name: String): Map<String, Any> {
        require(destination() != null)
        val tree = Uri.parse(preferences.getString("tree", null)!!)
        val folder = child(tree, child(tree, document(tree), "Transit Simple"), "پشتیبان‌گیری")
        cleanupPartials(tree, folder)
        var file: Uri? = null
        var complete = false
        try {
            file = DocumentsContract.createDocument(resolver, folder, "application/octet-stream", "$name.partial") ?: error("create")
            val descriptor = resolver.openFileDescriptor(file, "w") ?: error("open")
            ParcelFileDescriptor.AutoCloseOutputStream(descriptor).use { out ->
                out.write(bytes); out.flush(); out.fd.sync()
            }
            verify(file, bytes)
            file = DocumentsContract.renameDocument(resolver, file, name) ?: error("rename")
            verify(file, bytes)
            complete = true
            preferences.edit().putString("folder", folder.toString()).apply()
            return mapOf("uri" to file.toString(), "filename" to name, "size" to bytes.size,
                "destination" to "${destination()!!["label"]}")
        } finally {
            if (!complete && file != null) try { DocumentsContract.deleteDocument(resolver, file) } catch (_: Exception) {}
        }
    }

    private fun cleanupPartials(tree: Uri, folder: Uri) {
        val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, DocumentsContract.getDocumentId(folder))
        resolver.query(children, arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME), null, null, null)?.use { cursor ->
            while (cursor.moveToNext()) {
                if (Regex("transit-simple-[0-9TZ-]+-[a-f0-9-]+\\.transitsimplebackup\\.partial").matches(cursor.getString(1))) {
                    try { DocumentsContract.deleteDocument(resolver,
                        DocumentsContract.buildDocumentUriUsingTree(tree, cursor.getString(0))) } catch (_: Exception) {}
                }
            }
        }
    }

    private fun verify(file: Uri, expected: ByteArray) {
        val digest = MessageDigest.getInstance("SHA-256")
        var count = 0L
        resolver.openInputStream(file)!!.use { input ->
            val buffer = ByteArray(65536)
            while (true) { val n = input.read(buffer); if (n < 0) break; digest.update(buffer, 0, n); count += n }
        }
        require(count == expected.size.toLong() && MessageDigest.isEqual(digest.digest(), MessageDigest.getInstance("SHA-256").digest(expected)))
    }

    fun dispose() { channel.setMethodCallHandler(null); picker?.error("cancelled", "Activity closed", null); picker = null; worker.shutdown() }
    companion object { private const val REQUEST = 63841 }
}
