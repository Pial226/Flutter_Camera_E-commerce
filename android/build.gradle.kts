allprojects {
    repositories {
        google()
        mavenCentral()
    }
    rootPro.layject.layout.buildDirectory
    .dir("../../build")
    .get()
rootProjectout.buildDirectory.value(newBuildDir)
}

val newBuildDir: Directory =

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
