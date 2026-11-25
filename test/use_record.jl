# This file is a part of Julia. License is MIT: https://julialang.org/license

# The record of uses: while a process sets a holder with `jl_set_use_record`,
# the runtime puts into its table each thing that running code uses by a
# decision of the runtime. Compiled code lists what it calls and reads with no
# such decision, so the two together are what an evaluation depends on.

using Test

module UseRecordProbe
leaf(x) = (x, 1)
leaf(x::String) = x
other(x) = x - 1
@noinline wide(@nospecialize(x)) = x
global counter = 3
macro twice(e)
    return :(2 * $(esc(e)))
end
end

# The compiler removes a call with no effect whose value nothing reads, so the
# value of each probe goes here.
const probe_value = Ref{Any}()

# The objects that the runtime records while `f` runs.
function recorded_uses(f)
    holder = Any[Memory{Any}(undef, 32)]
    ccall(:jl_set_use_record, Cvoid, (Any,), holder)
    try
        probe_value[] = f()
    finally
        ccall(:jl_set_use_record, Cvoid, (Any,), nothing)
    end
    table = holder[1]::Memory{Any}
    return Any[table[i] for i in 1:2:length(table) if isassigned(table, i) && isassigned(table, i + 1)]
end

is_instance_of(@nospecialize(x), @nospecialize(f)) =
    x isa Core.MethodInstance && x.def isa Method && (x.def::Method).sig.parameters[1] === typeof(f)
has_instance_of(uses, @nospecialize(f)) = any(x -> is_instance_of(x, f), uses)
has_binding(uses, mod::Module, name::Symbol) =
    any(x -> x isa Core.Binding && x.globalref.mod === mod && x.globalref.name === name, uses)

@noinline call_dynamic(@nospecialize(f), @nospecialize(x)) = f(x)

@testset "the record of uses" begin
    P = UseRecordProbe

    # A dynamic call, also at a call site that ran before: each set of a
    # holder gives the method instance again.
    call_dynamic(P.leaf, 1)
    for _ in 1:3
        uses = recorded_uses(() -> call_dynamic(P.leaf, 1))
        @test has_instance_of(uses, P.leaf)
        @test !has_instance_of(uses, P.other)
    end
    # The record names the method instance of the call, not each one of the
    # function, and not the type of the function: the lookup of a call is no
    # read of the methods of the function.
    uses = recorded_uses(() -> call_dynamic(P.leaf, "a"))
    @test !any(x -> x isa Type, uses)
    @test any(x -> is_instance_of(x, P.leaf) && x.specTypes === Tuple{typeof(P.leaf), String}, uses)
    @test !any(x -> is_instance_of(x, P.leaf) && x.specTypes === Tuple{typeof(P.leaf), Int}, uses)

    # No holder: no record.
    holder = Any[Memory{Any}(undef, 32)]
    call_dynamic(P.other, 1)
    @test !any(i -> isassigned(holder[1], i), 1:32)

    # A macro call of the runtime, and `invoke`.
    uses = recorded_uses(() -> macroexpand(P, :(@twice 4)))
    @test has_instance_of(uses, getfield(P, Symbol("@twice")))
    uses = recorded_uses(() -> invoke(P.leaf, Tuple{Any}, Base.inferencebarrier("a")))
    @test any(x -> is_instance_of(x, P.leaf) && (x.def::Method).sig === Tuple{typeof(P.leaf), Any}, uses)

    # A call of a method instance with no compiled code and no lookup (the
    # call that compiled code makes with no dispatch): the record names the
    # instance whose code runs, which can be the one of the compilable
    # signature of the method.
    instance = Base.method_instance(P.wide, (Int,))
    arguments = Any[1]
    uses = recorded_uses(() -> GC.@preserve arguments ccall(:jl_invoke, Any, (Any, Ptr{Any}, UInt32, Any),
                                                             P.wide, arguments, 1, instance))
    @test probe_value[] === 1
    @test has_instance_of(uses, P.wide)

    # The interpreter: a call and the globals that it reads.
    uses = recorded_uses(() -> Core.eval(P, :(other(counter))))
    @test has_instance_of(uses, P.other)
    @test has_binding(uses, P, :other)
    @test has_binding(uses, P, :counter)
    @test has_binding(recorded_uses(() -> Core.eval(P, :counter)), P, :counter)

    # A global that code finds by its name, also a name that the module does not bind.
    name = Base.inferencebarrier(:counter)
    @test has_binding(recorded_uses(() -> getglobal(P, name)), P, :counter)
    @test has_binding(recorded_uses(() -> getfield(P, name)), P, :counter)
    absent = Base.inferencebarrier(:absent_name)
    @test has_binding(recorded_uses(() -> isdefined(P, absent)), P, :absent_name)
    @test has_binding(recorded_uses(() -> isdefinedglobal(P, absent)), P, :absent_name)

    # The names of a module.
    @test any(x -> x === P, recorded_uses(() -> names(P; all = true)))

    # The methods of a function, by reflection: the record has the tuple type
    # of the query, and for `applicable` the type of the function.
    is_query_of(@nospecialize(x), @nospecialize(f)) =
        x === typeof(f) || (x isa Type && (u = Base.unwrap_unionall(x); u isa DataType && u.name === Tuple.name &&
                                           !isempty(u.parameters) && u.parameters[1] === typeof(f)))
    for query in (() -> methods(P.leaf), () -> hasmethod(P.leaf, Tuple{Symbol}), () -> which(P.leaf, Tuple{Int}),
                  () -> applicable(Base.inferencebarrier(P.leaf), :a, :b))
        @test any(x -> is_query_of(x, P.leaf), recorded_uses(query))
    end
    @test any(x -> x === Tuple{typeof(P.leaf), Symbol}, recorded_uses(() -> hasmethod(P.leaf, Tuple{Symbol})))

    # A holder of another shape is an error.
    @test_throws TypeError ccall(:jl_set_use_record, Cvoid, (Any,), 1)
    @test_throws ErrorException ccall(:jl_set_use_record, Cvoid, (Any,), Any[1])
end
