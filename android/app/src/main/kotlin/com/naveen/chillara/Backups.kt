package com.naveen.chillara

import android.content.Context
import android.net.Uri
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document

/** Writes backups into the chosen folder and keeps only the newest few. */
object Backups {
    private val OURS = Regex("""chillara-\d{4}-\d{2}-\d{2}(-\d{4})?\.chillara""")

    fun write(context: Context, tree: Uri, name: String, bytes: ByteArray, keep: Int): Int {
        val cr = context.contentResolver
        val dir = DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))
        list(context, tree).filter { it.second == name }.forEach { DocumentsContract.deleteDocument(cr, it.first) }
        val file = DocumentsContract.createDocument(cr, dir, "application/octet-stream", name)!!
        cr.openOutputStream(file, "wt")!!.use { it.write(bytes) }
        // Only files with our own exact name pattern are ever removed.
        val old = list(context, tree).filter { OURS.matches(it.second) }.sortedByDescending { it.second }.drop(keep)
        old.forEach { DocumentsContract.deleteDocument(cr, it.first) }
        return old.size
    }

    private fun list(context: Context, tree: Uri): List<Pair<Uri, String>> {
        val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))
        val out = mutableListOf<Pair<Uri, String>>()
        context.contentResolver.query(children, arrayOf(Document.COLUMN_DOCUMENT_ID, Document.COLUMN_DISPLAY_NAME), null, null, null)?.use {
            while (it.moveToNext()) out += DocumentsContract.buildDocumentUriUsingTree(tree, it.getString(0)) to it.getString(1)
        }
        return out
    }
}
