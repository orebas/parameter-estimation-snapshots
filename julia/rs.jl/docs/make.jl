using Documenter
using RS
using AbstractAlgebra

makedocs(
    sitename = "RS",
    format = Documenter.HTML(),
    #modules = [RS],
    pages = [
        "Home" => "index.md",
        "API" => "api.md"
    ],
    remotes = nothing
)


deploydocs(
    repo = "https://gitlab.inria.fr/pace/rs.jl"
)
