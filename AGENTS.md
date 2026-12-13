# AGENTS.md

## build & test loop

run these as you work. fix issues before moving on.

    pith package check       type check (run after every change)
    pith package lint        convention violations
    pith package test        run tests
    pith fmt lib.pith          format code

## conventions

`pith lint` catches all of these, but here's the gist:

- functions that can fail return `T!`. use `!` to propagate errors.
- errors are values. `fail` makes one, `catch` supplies a fallback.
- function names: snake_case (e.g., fetch_user, parse_command)
- types: PascalCase (e.g., HttpClient, ParseError)
- private by default. `pub` to export.
- one file = one module. directory = namespace.

## finding things

    pith doc search "query"         search the standard library
    pith package inspect <package>          read a dependency package
    pith package inspect <package> --api    see just the public API
    pith package context <package>          compact context for agents
