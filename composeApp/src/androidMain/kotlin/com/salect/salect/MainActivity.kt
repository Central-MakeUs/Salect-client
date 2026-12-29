package com.salect.salect

import android.graphics.Color
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // 앱이 라이트 모드로 고정이라 시스템이 다크 모드여도 상태 바 아이콘을 어둡게 둔다.
        val lightBars = SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT)

        enableEdgeToEdge(statusBarStyle = lightBars, navigationBarStyle = lightBars)
        super.onCreate(savedInstanceState)

        setContent {
            App((application as SalectApplication).appContainer)
        }
    }
}
