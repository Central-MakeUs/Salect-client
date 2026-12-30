package com.salect.salect.storage

import com.salect.salect.domain.common.AppError
import com.salect.salect.domain.common.AppResult
import com.salect.salect.domain.ocr.CaptureFileStore
import com.salect.salect.logging.logError
import java.io.File
import java.io.IOException
import java.util.UUID

/** 고른 캡처의 복사본을 두는 임시 폴더. 원본은 건드리지 않는다. */
class CaptureTemporaryStore(
    private val directory: File = File(System.getProperty("java.io.tmpdir"), "salect-captures")
) : CaptureFileStore {
    /** 성공하면 복사본의 경로를 담는다. */
    fun copy(source: File): AppResult<String> {
        val target = File(directory, UUID.randomUUID().toString())

        return try {
            source.copyTo(target)
            AppResult.Success(target.path)
        } catch (e: IOException) {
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
