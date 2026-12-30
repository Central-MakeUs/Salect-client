package com.salect.salect.storage

import android.content.Context
import android.net.Uri
import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.ocr.CaptureFileStore
import com.salect.salect.logging.logError
import java.io.File
import java.io.FileNotFoundException
import java.util.UUID

/** 사진첩에서 고른 캡처의 복사본을 두는 임시 폴더. 사진첩의 원본은 건드리지 않는다. */
class CaptureTemporaryStore(context: Context) : CaptureFileStore {
    private val contentResolver = context.applicationContext.contentResolver

    private val directory = File(context.applicationContext.cacheDir, "captures")

    private fun write(source: Uri, target: File) {
        val input = contentResolver.openInputStream(source) ?: throw FileNotFoundException()

        directory.mkdirs()
        input.use { from -> target.outputStream().use { to -> from.copyTo(to) } }
    }

    /** 성공하면 복사본의 경로를 담는다. */
    fun copy(source: Uri): AppResult<String> {
        val target = File(directory, UUID.randomUUID().toString())

        return try {
            write(source, target)
            AppResult.Success(target.path)
        } catch (e: Exception) {
            remove(target.path)
            AppResult.Failure(AppError.Unknown(e))
        }
    }

    /** 읽는 도중 앱이 종료돼 남은 복사본을 지운다. 앱을 켤 때 부른다. */
    fun removeAll() {
        if (directory.exists() && !directory.deleteRecursively()) {
            logError("CaptureTemporaryStore", "임시 캡처 전체 삭제 실패")
        }
    }

    override fun remove(imagePath: String) {
        val file = File(imagePath)

        if (file.exists() && !file.delete()) {
            logError("CaptureTemporaryStore", "임시 캡처 삭제 실패")
        }
    }
}
