package odin_build

import "core:fmt"
import "core:log"
import "core:os"
import "core:strings"

BuildMode :: enum {
	exe,
	dll,
	static,
	obj,
	llvmIR,
}

BuildArgs :: struct {
	linker_args: []string,
	mode:        BuildMode,
}

Project :: struct {
	build_args: BuildArgs,
	app_name:   string,
	debug:      bool,
	src_dir:    string,
}

odin_build_run :: proc(project: Project, build: bool = false) {
	// context.logger = log.create_console_logger()
	defer free_all(context.temp_allocator)

	log.debugf("Running the Odin build. Options: %v", project)
	working_dir, err := os.getwd(context.temp_allocator)
	if err != nil {
		log.info("unable to get working dir: %v", err)
		os.exit(1)
	}

	command := make([dynamic]string, allocator = context.temp_allocator)
	append(&command, "odin")

	if !build {
		append(&command, "run")
	} else {
		append(&command, "build")
	}

	append(&command, project.src_dir)

	if project.debug {
		append(&command, "-debug")
	}

	append(
		&command,
		strings.concatenate(
			[]string{"-out=", project.app_name},
			allocator = context.temp_allocator,
		),
	)

	append(
		&command,
		strings.concatenate(
			[]string{"-define=APP_NAME=", project.app_name},
			allocator = context.temp_allocator,
		),
	)

	if project.build_args.linker_args != nil && len(project.build_args.linker_args) > 0 {
		linker_flags := strings.concatenate(
			project.build_args.linker_args,
			allocator = context.temp_allocator,
		)

		append(
			&command,
			strings.concatenate(
				[]string{"-extra-linker-flags=", linker_flags},
				allocator = context.temp_allocator,
			),
		)
	}

	if build {
		build_mode := "exe"

		switch project.build_args.mode {
		case .exe:
			build_mode = "exe"
		case .dll:
			build_mode = "dll"
		case .static:
			build_mode = "static"
		case .obj:
			build_mode = "obj"
		case .llvmIR:
			build_mode = "llvm-ir"
		}
		append(
			&command,
			strings.concatenate(
				[]string{"-build-mode=", build_mode},
				allocator = context.allocator,
			),
		)

	}

	process_desc := os.Process_Desc {
		working_dir = working_dir,
		command     = command[:],
		env         = nil,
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
