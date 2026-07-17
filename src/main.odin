package main

import "core:fmt"


APP_NAME :: #config(APP_NAME, "undefined")

main :: proc() {
    fmt.println("Hellope! App name=", APP_NAME)
}
