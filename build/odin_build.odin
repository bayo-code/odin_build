package odin_build

import "core:os"
import "core:log"
import "core:flags"
import "core:fmt"
import "core:strings"

BuildAction :: enum {
    run,
    build,
}


Options :: struct {
    debug: bool `usage:"Pass -debug=false flag to the Odin compiler. true by default"`,
    action: BuildAction `usage:"Build action: build|run. Default is run"`,
    src_dir: string `usage:"The source directory of the code to build. Default is 'src'"`,
    usage: bool `usage:"Show help"`,
}

odin_build_run :: proc(args: []string, app_name := "app") {
    context.logger = log.create_console_logger()
    defer free_all(context.temp_allocator)

    opt := Options {
        debug   = true,
        action  = .run,
        src_dir = "src",
    }
    style: flags.Parsing_Style = .Odin

    flags.parse_or_exit(&opt, args, style, allocator = context.temp_allocator)

    if opt.usage {
        flags.write_usage(os.to_stream(os.stdout), string)
        os.exit(0)
    }

    log.debugf("Running the Odin build. Options: %v", opt)
    working_dir, err := os.getwd(context.temp_allocator)
    if err != nil {
        log.info("unable to get working dir: %v", err)
        os.exit(1)
    }

    command := make([dynamic]string, allocator = context.temp_allocator)
    append(&command, "odin")

    if opt.action == .run {
        append(&command, "run")
    } else {
        append(&command, "build")
    }

    append(&command, opt.src_dir)

    if opt.debug {
        append(&command, "-debug")
    }

    append(&command, strings.concatenate([]string{"-out=", app_name}, allocator=context.temp_allocator))

    append(&command, strings.concatenate([]string{"-define=APP_NAME=", app_name}, allocator=context.temp_allocator))

    process_desc := os.Process_Desc {
        working_dir = working_dir,
        command = command[:],
        env = nil,
    }

    log.debugf("Running command: %v\n", command)

    state, sout, serr, perr := os.process_exec(process_desc, context.temp_allocator)
    if perr != nil {
        log.debugf("perr: %v\n", perr)
        assert(false, "process exec error!")
    }
    // log.debugf("Process exec state: %v\n", state)
    fmt.printf("%s", sout)
    fmt.printf("%s", serr)

}
