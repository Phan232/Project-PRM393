allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// Sửa lỗi: Cấu hình trực tiếp Namespace không cần qua afterEvaluate
subprojects {
    plugins.forEach { plugin ->
        if (plugin.javaClass.name.contains("AndroidPlugin") ||
            plugin.javaClass.name.contains("LibraryPlugin") ||
            plugin.javaClass.name.contains("AppPlugin")) {

            val androidExtension = extensions.findByName("android")
            if (androidExtension != null) {
                try {
                    val getNamespace = androidExtension.javaClass.getMethod("getNamespace")
                    val setNamespace = androidExtension.javaClass.getMethod("setNamespace", String::class.java)

                    if (getNamespace.invoke(androidExtension) == null) {
                        val manifestFile = file("src/main/AndroidManifest.xml")
                        if (manifestFile.exists()) {
                            val dbFactory = javax.xml.parsers.DocumentBuilderFactory.newInstance()
                            val dBuilder = dbFactory.newDocumentBuilder()
                            val doc = dBuilder.parse(manifestFile)
                            doc.documentElement.normalize()
                            val packageName = doc.documentElement.getAttribute("package")

                            if (packageName.isNotEmpty()) {
                                setNamespace.invoke(androidExtension, packageName)
                            }
                        }
                    }
                } catch (e: Exception) {
                    // Bỏ qua nếu không lấy được thông tin
                }
            }
        }
    }
}