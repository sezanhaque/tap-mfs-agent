package com.trustaxiatapay.agentapp.service

import android.app.Activity
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.database.Cursor
import android.graphics.Bitmap
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.util.Log
import androidx.annotation.RequiresApi
import androidx.core.content.FileProvider
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream
import java.io.OutputStream
import java.util.Date

/**
 * An image service class to handle image related operations.
 *
 * @param context [Context] The application context
 * @param albumName [String] The name of the album to save the images in
 *
 * @author : Sayedul Haque Sarker Sezan
 * */
class ImageService(private val context: Context, private val albumName: String = "TAP") {

    /**
     * Save the given bitmap to the device's storage.
     *
     * @param bitmap [Bitmap] to save
     * @param fileName [String] of the file to save
     * @return [Uri] of the saved image or null if failed
     *
     * @author : Sayedul Haque Sarker Sezan
     */
    @RequiresApi(Build.VERSION_CODES.FROYO)
    fun saveBitmap(bitmap: Bitmap, fileName: String): Uri? {
        var fos: OutputStream? = null
        var imageUri: Uri? = null
        try {
            imageUri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val resolver = context.contentResolver
                val contentValues = ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                    put(MediaStore.MediaColumns.MIME_TYPE, "image/png")
                    put(
                        MediaStore.MediaColumns.RELATIVE_PATH,
                        Environment.DIRECTORY_PICTURES + File.separator + albumName
                    )
                }
                val uri =
                    resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, contentValues)
                fos = uri?.let { resolver.openOutputStream(it) }
                uri
            } else {
                val imagesDir = File(
                    Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES),
                    albumName
                )
                if (!imagesDir.exists()) imagesDir.mkdirs()

                val imageFile = File(imagesDir, "$fileName.png")
                fos = FileOutputStream(imageFile)
                FileProvider.getUriForFile(
                    context,
                    "${context.packageName}.fileprovider",
                    imageFile
                )
            }

            fos?.use {
                bitmap.compress(Bitmap.CompressFormat.PNG, 100, it)
                it.flush()
            }
            Log.e("ImageService", "Image saved: $imageUri")
        } catch (e: Exception) {
            Log.e("ImageService", "Error saving image.", e)
            imageUri = null
        } finally {
            fos?.close()
        }
        return imageUri
    }

    /**
     * Open the image in the device's gallery.
     *
     * @param imagePath [String] The path of the image to open
     * @param activity Activity
     *
     * @author : Sayedul Haque Sarker Sezan
     */
    fun openImage(imagePath: String, activity: Activity) {
        try {
            val imageUri = Uri.parse(imagePath)
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(imageUri, "image/*")
                flags = Intent.FLAG_GRANT_READ_URI_PERMISSION
            }
            activity.startActivity(intent)
        } catch (e: Exception) {
            Log.e("ImageService", "Error opening image.", e)
        }
    }

    /**
     * Share the image via other apps.
     *
     * @param imageUri [Uri] The Uri of the image to share
     * @param activity [Activity]
     *
     * @author : Sayedul Haque Sarker Sezan
     */
    fun shareImage(imageUri: Uri, activity: Activity) {
        try {
            val shareIntent = Intent(Intent.ACTION_SEND).apply {
                type = "image/png"
                putExtra(Intent.EXTRA_STREAM, imageUri)
                flags = Intent.FLAG_GRANT_READ_URI_PERMISSION
            }
            activity.startActivity(Intent.createChooser(shareIntent, "Share Image"))
            Log.e("ImageService", "Sharing Image: ${Uri.parse(imageUri.path)}")
        } catch (e: Exception) {
            Log.e("ImageService", "Error sharing image.", e)
        }
    }

    /**
     * Convert a content Uri to a file path.
     * It will create a temporary file in the cache directory.
     *
     * @param uri [Uri] The content Uri to convert
     * @return The file path as a [String], or null if it fails
     *
     * @author : Sayedul Haque Sarker Sezan
     */
    fun getFileFromUri(uri: Uri): String? {
        try {
            val inputStream: InputStream? = context.contentResolver.openInputStream(uri)
            inputStream?.let {
                val fileName = getFileName(uri)
                val tempFile = File(context.cacheDir, fileName)
                tempFile.outputStream().use { outputStream ->
                    inputStream.copyTo(outputStream)
                }
                return tempFile.absolutePath
            }
        } catch (e: Exception) {
            Log.e("ImageService", "Error getting file from Uri", e)
        }
        return null
    }

    /**
     * Get the file name from a content Uri.
     *
     * @param uri [Uri] The content Uri
     * @return The file name [String]
     *
     * @author : Sayedul Haque Sarker Sezan
     */
    private fun getFileName(uri: Uri): String {
        var name = "temp_file_${Date().time}"
        val cursor: Cursor? = context.contentResolver.query(uri, null, null, null, null)
        cursor?.use {
            if (it.moveToFirst()) {
                val nameIndex = it.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (nameIndex != -1) {
                    name = it.getString(nameIndex)
                }
            }
        }
        return name
    }
}
