# This file is a part of Julia. License is MIT: https://julialang.org/license

# Compile apart from load: one process compiles functions into objects with
# `jl_emit_object`, and a new process installs the objects with
# `jl_install_objects` and calls the functions with no compile.

using Test

const compile_apart_script = """
using Serialization
const C = Base.Compiler
greet(x::Int) = (3x + 1, :apart, "apart")
mode, dir = ARGS
mi = Base.method_instance(Tuple{typeof(greet), Int})
world = Base.get_world_counter()
if mode == "write"
    codeinfos = C.typeinf_ext_toplevel(Any[mi], UInt[world], C.TRIM_NO, false)[1]
    object, slots, functions = ccall(:jl_emit_object, Any, (Any, Any), codeinfos, nothing)
    write(joinpath(dir, "object.o"), object)
    serialize(joinpath(dir, "table.jls"),
              (Any[slots...], [(C.get_ci_mi(f[1]).specTypes, f[2], f[3], f[4]) for f in functions]))
else
    slots, entries = deserialize(joinpath(dir, "table.jls"))
    functions = Any[]
    for (types, api, invoke, specptr) in entries
        ci = C.typeinf_ext(C.NativeInterpreter(world), Base.method_instance(types), C.SOURCE_MODE_NOT_REQUIRED)
        push!(functions, Core.svec(ci, Int32(api), invoke, specptr))
    end
    object = read(joinpath(dir, "object.o"))
    Base.cumulative_compile_timing(true)
    before = Base.cumulative_compile_time_ns()[1]
    n = ccall(:jl_install_objects, Cint, (Any, Any, Any), Any[Core.svec(object, "jl_object", slots)], functions, Any[])
    y = Base.invokelatest(greet, 13)
    compiled = Base.cumulative_compile_time_ns()[1] - before
    print(n, " ", repr(y), " ", compiled)
end
"""

# Two parts: `outer` and `inner` each in an object of its own. The call of
# `outer` to `inner` is a call to another part, which the install links.
const compile_apart_parts_script = """
using Serialization
const C = Base.Compiler
@noinline inner(x::Int) = 3x + 1
outer(x::Int) = 2 * inner(x)
mode, dir = ARGS
mi = Base.method_instance(Tuple{typeof(outer), Int})
world = Base.get_world_counter()
if mode == "write"
    codeinfos = C.typeinf_ext_toplevel(Any[mi], UInt[world], C.TRIM_NO, false)[1]
    pairs = [codeinfos[i:i+1] for i in 1:2:length(codeinfos) if codeinfos[i] isa Core.CodeInstance]
    cis = Any[p[1] for p in pairs]
    names = Any["part_\$k" for k in eachindex(pairs)]
    parts = [ccall(:jl_emit_object, Any, (Any, Any), Any[p...], Core.svec("part_\$k", cis, names))
             for (k, p) in enumerate(pairs)]
    serialize(joinpath(dir, "parts.jls"),
              [(Vector{UInt8}(o[1]), "part_\$k", Any[o[2]...],
                [(C.get_ci_mi(f[1]).specTypes, f[2], f[3], f[4]) for f in o[3]], [c[3] for c in o[4]])
               for (k, o) in enumerate(parts)])
else
    stored = deserialize(joinpath(dir, "parts.jls"))
    objects = Any[]
    functions = Any[]
    for (object, prefix, slots, entries, calls) in stored
        push!(objects, Core.svec(object, prefix, slots))
        for (types, api, invoke, specptr) in entries
            ci = C.typeinf_ext(C.NativeInterpreter(world), Base.method_instance(types), C.SOURCE_MODE_NOT_REQUIRED)
            push!(functions, Core.svec(ci, Int32(api), invoke, specptr))
        end
    end
    calls = sum(s -> length(s[5]), stored)
    Base.cumulative_compile_timing(true)
    before = Base.cumulative_compile_time_ns()[1]
    n = ccall(:jl_install_objects, Cint, (Any, Any, Any), objects, functions, Any[])
    y = Base.invokelatest(outer, 13)
    compiled = Base.cumulative_compile_time_ns()[1] - before
    print(length(objects), " ", calls, " ", n, " ", y, " ", compiled)
end
"""

@testset "compile apart from load" begin
    mktempdir() do dir
        file = joinpath(dir, "script.jl")
        write(file, compile_apart_script)
        run(`$(Base.julia_cmd()) --startup-file=no $file write $dir`)
        @test isfile(joinpath(dir, "object.o"))
        # One code instance gets the code of the object, the call gives the
        # right answer, and no compile runs.
        @test readchomp(`$(Base.julia_cmd()) --startup-file=no $file install $dir`) == "1 (40, :apart, \"apart\") 0"
    end
end

@testset "compile apart from load, in parts" begin
    mktempdir() do dir
        file = joinpath(dir, "script.jl")
        write(file, compile_apart_parts_script)
        run(`$(Base.julia_cmd()) --startup-file=no $file write $dir`)
        # Two objects and one call between them; both code instances get code,
        # the call gives the right answer, and no compile runs.
        @test readchomp(`$(Base.julia_cmd()) --startup-file=no $file install $dir`) == "2 1 2 80 0"
    end
end

# The object of a part must not depend on what the process emitted before it:
# codegen names the adapters of a `@cfunction` with a counter of the process, and
# a part keeps them as definitions of its own.
const compile_apart_names_script = """
const C = Base.Compiler
callback(x::Cint)::Cint = x + Cint(1)
with_callback(x::Cint) = ccall(@cfunction(callback, Cint, (Cint,)), Cint, (Cint,), x)
mi = Base.method_instance(Tuple{typeof(with_callback), Cint})
codeinfos = C.typeinf_ext_toplevel(Any[mi], UInt[Base.get_world_counter()], C.TRIM_NO, false)[1]
pairs = [codeinfos[i:i+1] for i in 1:2:length(codeinfos) if codeinfos[i] isa Core.CodeInstance]
cis = Any[p[1] for p in pairs]
names = Any["part_\$k" for k in eachindex(pairs)]
k = findfirst(p -> C.get_ci_mi(p[1]) === mi, pairs)
emit() = Vector{UInt8}(ccall(:jl_emit_object, Any, (Any, Any), Any[pairs[k]...], Core.svec("part_\$k", cis, names))[1])
print(emit() == emit())
"""

@testset "compile apart from load: the same part two times" begin
    mktempdir() do dir
        file = joinpath(dir, "script.jl")
        write(file, compile_apart_names_script)
        @test readchomp(`$(Base.julia_cmd()) --startup-file=no $file`) == "true"
    end
end

# A process writes the changes of its session as a package file: a module of its
# own, and a method that it added to a module of an image. The writer of a
# package file lists a method for the load only when no image holds its module,
# so the process names that method (`jl_set_session_methods`). A new process
# restores the file: with the list the method is active and has its code, and
# without the list no call finds it.
const session_methods_write_script = """
const out = ARGS[1]
const object_file = joinpath(out, "SessionChanges.o.a")
const header_file = joinpath(out, "SessionChanges.ji")
const new_code = Any[]    # the runtime does not keep the list of new code alive
function set_option!(name::Symbol, value)
    index = findfirst(==(name), fieldnames(Base.JLOptions))
    T = fieldtype(Base.JLOptions, index)
    p = Ptr{T}(cglobal(:jl_options, Base.JLOptions)) + fieldoffset(Base.JLOptions, index)
    unsafe_store!(p, value isa String ? pointer(value) : T(value))
end
# The module of the changes is the module of the build: a new root of a method
# gets its key.
function begin_session()
    set_option!(:incremental, 1)
    set_option!(:outputji, header_file)
    m = Core.eval(Base.__toplevel__, :(module SessionChanges
        const methods = Any[]
    end))
    set_option!(:outputji, C_NULL)
    set_option!(:incremental, 0)
    return m
end
const SessionChanges = begin_session()
Core.eval(Base, :(sum(x::Val{:session_probe}) = 42))
push!(SessionChanges.methods, which(sum, (Val{:session_probe},)))
precompile(sum, (Val{:session_probe},))
ccall(:jl_set_newly_inferred, Cvoid, (Any,), new_code)
ccall(:jl_tag_newly_inferred_enable, Cvoid, ())
ccall(:jl_push_newly_inferred, Cvoid, (Any,), Base.method_instance(sum, (Val{:session_probe},)).cache)
ccall(:jl_tag_newly_inferred_disable, Cvoid, ())
ARGS[2] == "list" && ccall(:jl_set_session_methods, Cvoid, (Any,), SessionChanges.methods)
# The exit of Julia writes the package file.
function finish()
    set_option!(:incremental, 1)
    set_option!(:outputo, object_file)
    set_option!(:outputji, header_file)
    exit(0)
end
finish()
"""

const session_methods_load_script = """
const out = ARGS[1]
const header_file = joinpath(out, "SessionChanges.ji")
header = open(io -> (Base.isvalid_cache_header(io); Base.parse_cache_header(io, header_file)), header_file)
depmods = Any[something(Base.maybe_loaded_precompile(key, id), Base.maybe_root_module(key)) for (key, id) in header[3]]
restored = ccall(:jl_restore_package_image_from_file, Any, (Cstring, Any, Cint, Cstring, Cint),
                 joinpath(out, "SessionChanges.so"), depmods, false, "SessionChanges", false)
restored isa Exception && throw(restored)
Base.ReinferUtils.insert_backedges_typeinf(restored[3])
answer = try
    string(Base.invokelatest(sum, Val(:session_probe)))
catch e
    e isa MethodError ? "no method" : rethrow()
end
compiled = count(x -> x isa Core.CodeInstance && x.max_world == typemax(UInt), restored[3])
print(answer, " ", compiled >= 1)
"""

@testset "a package file with a method of the session for a module of an image" begin
    mktempdir() do dir
        write_file = joinpath(dir, "write.jl")
        load_file = joinpath(dir, "load.jl")
        write(write_file, session_methods_write_script)
        write(load_file, session_methods_load_script)
        for (mode, answer) in (("list", "42 true"), ("none", "no method true"))
            out = mkpath(joinpath(dir, mode))
            run(`$(Base.julia_cmd()) --startup-file=no --threads=1 $write_file $out $mode`)
            Base.Linking.link_image(joinpath(out, "SessionChanges.o.a"), joinpath(out, "SessionChanges.so"))
            @test readchomp(`$(Base.julia_cmd()) --startup-file=no $load_file $out`) == answer
        end
    end
end
