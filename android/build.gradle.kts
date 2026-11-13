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

    // Silence transitive Java deprecation noise (e.g. geolocator_android).
    tasks.withType<JavaCompile>().configureEach {
        options.compilerArgs.add("-Xlint:-deprecation")
    }
}
// Do not use evaluationDependsOn(":app") — it can recurse and throw StackOverflowError.

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
