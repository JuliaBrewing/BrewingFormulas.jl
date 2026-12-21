# Print units as in the REPL on macOS, e.g. `L⁻¹` instead of `L^-1`
ENV["UNITFUL_FANCY_EXPONENTS"] = "true"

using Documenter
using Unitful
using UnitfulBrewing
using BrewingFormulas

DocMeta.setdocmeta!(BrewingFormulas, :DocTestSetup,
                    :(using Unitful, UnitfulBrewing, BrewingFormulas); recursive = true)

# The list of references is kept at the root of the repository, in REFERENCES.md, and
# copied into the documentation when it is built.
let refs = read(joinpath(@__DIR__, "..", "REFERENCES.md"), String)
    header = """
    ```@meta
    EditURL = "https://github.com/JuliaBrewing/BrewingFormulas.jl/blob/main/REFERENCES.md"
    ```

    """
    write(joinpath(@__DIR__, "src", "references.md"), header * refs)
end

# The calculators of the pages: the formulas compiled to WebAssembly with the harness of
# wasm/ (see "Calculators" in CONTRIBUTING.md), one module per section, with the manifest
# read by assets/calculators.js. Set BREWINGFORMULAS_CALCULATORS=false to build the docs
# without them (the pages then say that the calculators could not be loaded).
if get(ENV, "BREWINGFORMULAS_CALCULATORS", "true") != "false"
    let wasm = joinpath(@__DIR__, "..", "wasm"), julia = Base.julia_cmd(), t0 = time()
        run(`$julia --project=$wasm -e "using Pkg; Pkg.instantiate()"`)
        run(`$julia --project=$wasm $(joinpath(wasm, "build.jl")) $(joinpath(@__DIR__, "src", "assets", "calculators"))`)
        @info "Calculators built in $(round(Int, time() - t0)) s"
    end
end

makedocs(;
    modules = [BrewingFormulas],
    sitename = "BrewingFormulas.jl",
    authors = "Ricardo Rosa",
    format = Documenter.HTML(;
        prettyurls = get(ENV, "CI", "false") == "true",
        canonical = "https://JuliaBrewing.github.io/BrewingFormulas.jl",
        edit_link = "main",
        assets = ["assets/calculators.css", "assets/calculators.js"],
    ),
    pages = [
        "Home" => "index.md",
        "Conventions and models" => "conventions.md",
        "Formulas" => [
            "Gravity and extract" => "gravity.md",
            "Attenuation and alcohol" => "attenuation.md",
            "Refractometer" => "refractometer.md",
            "Color" => "color.md",
            "Bitterness" => "bitterness.md",
            "Mash" => "mash.md",
            "Boil and volumes" => "boil.md",
            "Carbonation" => "carbonation.md",
            "Yeast" => "yeast.md",
            "Water" => "water.md",
        ],
        "References" => "references.md",
    ],
)

deploydocs(;
    repo = "github.com/JuliaBrewing/BrewingFormulas.jl",
    devbranch = "main",
    push_preview = false,
)
