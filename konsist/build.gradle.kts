plugins {
    alias(libs.plugins.kotlinJvm)
}

dependencies {
    testImplementation(libs.konsist)
    testImplementation(libs.kotlin.testJunit)
}

tasks.test {
    // 다른 모듈의 소스를 읽어 검사하므로, 소스가 바뀌면 다시 실행되도록 입력으로 등록한다.
    inputs.files(
        rootProject.fileTree("shared/src"),
        rootProject.fileTree("composeApp/src"),
        rootProject.files(
            "gradle/libs.versions.toml",
            "shared/build.gradle.kts",
            "iosApp/iosApp.xcodeproj/project.pbxproj"
        )
    ).withPathSensitivity(PathSensitivity.RELATIVE)
    testLogging {
        exceptionFormat = org.gradle.api.tasks.testing.logging.TestExceptionFormat.FULL
        showStackTraces = false
    }
}
