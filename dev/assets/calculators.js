// The calculators of the documentation. Each `<div data-calculator="id">` of a page gets a
// form built from the manifest (assets/calculators/calculators.json, generated from
// wasm/calculators.jl), and on every change of an input it calls the entries of the
// calculator, compiled from BrewingFormulas to WebAssembly, and writes their results. All
// the units and formulas are in Julia: this file only builds the form, calls the entries
// and formats the numbers. See "Calculators" in CONTRIBUTING.md.
(() => {
    "use strict";

    // the folder of the modules and the manifest, next to this script
    const DIR = new URL("calculators/", document.currentScript.src);

    // WasmTarget's modules keep their strings in WebAssembly GC arrays; the host functions
    // that turn them into JavaScript strings (used in the messages of errors) call Dart's
    // small standalone helper, instantiated with the JS string builtins, as WasmTarget's
    // own runner and wasm/run.mjs do
    const HELPER =
        "AGFzbQEAAAABOQledwFeeAFebwFgA2MAf38BZG9gA29jAH8Bf2ADZAF/fwFkb2ADZAB/fwFkb2ADb2QAfwBgAAFkAgJHAg53YXNtOmpzLXN0cmluZxFmcm9tQ2hhckNvZGVBcnJheQADDndhc206anMtc3RyaW5nEWludG9DaGFyQ29kZUFycmF5AAQDBQQFBgcIB2AEFHN0cmluZ0Zyb21Bc2NpaUJ5dGVzAAIXc3RyaW5nRnJvbUNoYXJDb2RlQXJyYXkAAxVzdHJpbmdUb0NoYXJDb2RlQXJyYXkABBNlbXB0eUV4dGVyblJlZkFycmF5AAUKagRGAgF/AWQAIAIhA0EAIAL7BgAhBAJAA0AgA0F/aiEDIANBAEgNASAEIAMgACADIAFq+w0B+w4ADAALAAsgBEEAIAT7DxAACw0AIAAgASABIAJqEAALCwAgACABIAIQARoLBwBBAPsHAgs=";
    const OPTIONS = { builtins: ["js-string"], importedStringConstants: "" };

    const UNSUPPORTED =
        "This calculator runs the formulas of BrewingFormulas compiled to WebAssembly, which " +
        "needs WebAssembly GC and the JavaScript string builtins: Chrome or Edge 130 or later, " +
        "Firefox 134 or later, or Safari 26.2 or later.";
    const NOT_BUILT =
        "The calculators could not be loaded: they are built with the documentation " +
        "(see CONTRIBUTING.md).";

    // the helper, which also tells whether the browser has both features: its module uses
    // GC arrays and imports `wasm:js-string`, so it fails to compile or instantiate without them
    function makeHelper() {
        try {
            const bytes = Uint8Array.from(atob(HELPER), c => c.charCodeAt(0));
            return new WebAssembly.Instance(new WebAssembly.Module(bytes, OPTIONS), {});
        } catch (e) {
            return null;
        }
    }

    // the host functions a module may import from WasmTarget's standalone runtime
    function imports(helper) {
        const h = helper.exports;
        return { dart: {
            stackTraceGetCurrent: () => new Error().stack,
            stackTraceToString: t => String(t),
            stringFromAsciiBytes: (a, s, l) => h.stringFromAsciiBytes(a, s, l),
            stringFromCharCodeArray: (a, s, l) => h.stringFromCharCodeArray(a, s, l),
            print: l => console.error(String(l)),
        } };
    }

    // the manifest and the modules, each fetched once, when a page first needs it
    let manifest = null;
    const modules = new Map();

    function getManifest() {
        manifest ??= fetch(new URL("calculators.json", DIR)).then(r => {
            if (!r.ok) throw new Error(r.statusText);
            return r.json();
        });
        return manifest;
    }

    function getModule(m, name, helper) {
        if (!modules.has(name)) {
            modules.set(name, fetch(new URL(m.modules[name].file, DIR))
                .then(r => { if (!r.ok) throw new Error(r.statusText); return r.arrayBuffer(); })
                .then(b => WebAssembly.instantiate(b, imports(helper), OPTIONS))
                .then(r => r.instance.exports));
        }
        return modules.get(name);
    }

    // a small helper to make an element with a class and text
    function el(tag, cls, text) {
        const e = document.createElement(tag);
        if (cls) e.className = cls;
        if (text !== undefined) e.textContent = text;
        return e;
    }

    function message(div, text) {
        div.replaceChildren(el("p", "calculator-message", text));
    }

    // the label of an output, with its unit
    const withUnit = (label, unit) => unit ? `${label} (${unit})` : label;

    // builds the calculator `spec` in `div`, calling the entries in `exports`
    function build(div, spec, exports) {
        const box = el("div", "calculator");
        box.append(el("p", "calculator-title", spec.title));

        // the inputs: one number field per input, with its unit
        const fields = spec.inputs.map(input => {
            const label = el("label", "calculator-input");
            const field = el("input");
            Object.assign(field, { type: "number", min: input.min, max: input.max,
                                   step: input.step, value: input.default });
            label.append(el("span", "calculator-label", input.label), field,
                         el("span", "calculator-unit", input.unit));
            box.append(label);
            return field;
        });

        // the outputs: a table with a column per output and a row per model (one row
        // without models)
        const table = el("table", "calculator-outputs");
        const head = el("tr");
        if (spec.models) head.append(el("th", "", "Model"));
        spec.outputs.forEach(o => head.append(el("th", "", withUnit(o.label, o.unit))));
        table.append(head);
        const cells = spec.exports.map((row, i) => {
            const tr = el("tr");
            if (spec.models) tr.append(el("td", "calculator-model", spec.models[i]));
            const tds = row.map(() => el("td", "calculator-value"));
            tr.append(...tds);
            table.append(tr);
            return tds;
        });
        box.append(table);
        div.replaceChildren(box);

        // computes every output with the current inputs: an empty or invalid field, or an
        // entry that throws, shows a dash
        function update() {
            const args = fields.map(f => f.valueAsNumber);
            const valid = args.every(Number.isFinite);
            spec.exports.forEach((row, i) => row.forEach((name, j) => {
                let text = "—";
                if (valid) {
                    try {
                        const r = exports[name](...args);
                        if (Number.isFinite(r)) text = r.toFixed(spec.outputs[j].digits);
                    } catch (e) {
                        console.error(`calculator ${name}:`, e);
                    }
                }
                cells[i][j].textContent = text;
            }));
        }
        fields.forEach(f => f.addEventListener("input", update));
        update();
    }

    async function init() {
        const divs = document.querySelectorAll("div[data-calculator]");
        if (divs.length === 0) return;
        const helper = makeHelper();
        if (helper === null) {
            divs.forEach(div => message(div, UNSUPPORTED));
            return;
        }
        let m;
        try {
            m = await getManifest();
        } catch (e) {
            divs.forEach(div => message(div, NOT_BUILT));
            return;
        }
        for (const div of divs) {
            const id = div.dataset.calculator;
            const spec = m.calculators[id];
            if (!spec) {
                message(div, `Unknown calculator "${id}".`);
                continue;
            }
            message(div, "Loading the calculator…");
            getModule(m, spec.module, helper)
                .then(exports => build(div, spec, exports))
                .catch(e => { console.error(e); message(div, NOT_BUILT); });
        }
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", init);
    } else {
        init();
    }
})();
