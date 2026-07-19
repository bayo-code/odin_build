package odin_build

main :: proc() {
    build_args: BuildArgs = {
        mode = .exe,
    }

    project: Project = {
        app_name = "build_app",
        debug = true,
        src_dir = "src",
        build_args = build_args,
    }

    odin_build_run(project, build = false)
}
