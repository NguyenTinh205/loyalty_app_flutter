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

subprojects {
    val prj = this
    val configureAndroid = {
        val android = prj.extensions.findByName("android")
        if (android != null) {
            try {
                val getNamespace = android.javaClass.getMethod("getNamespace")
                val namespace = getNamespace.invoke(android)
                if (namespace == null) {
                    val setNamespace = android.javaClass.getMethod("setNamespace", String::class.java)
                    val manifestFile = prj.file("src/main/AndroidManifest.xml")
                    if (manifestFile.exists()) {
                        val manifestXml = manifestFile.readText()
                        val packagePattern = java.util.regex.Pattern.compile("package=\"([^\"]+)\"")
                        val matcher = packagePattern.matcher(manifestXml)
                        if (matcher.find()) {
                            val packageName = matcher.group(1)
                            setNamespace.invoke(android, packageName)
                        } else {
                            setNamespace.invoke(android, "com.example.${prj.name.replace("-", "_")}")
                        }
                    } else {
                        setNamespace.invoke(android, "com.example.${prj.name.replace("-", "_")}")
                    }
                }
            } catch (e: Exception) {
                // Ignore
            }
        }
    }

    if (prj.state.executed) {
        configureAndroid()
    } else {
        prj.afterEvaluate {
            configureAndroid()
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
