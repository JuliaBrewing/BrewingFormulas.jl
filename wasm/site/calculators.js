// The online calculators of BrewingFormulas. The page has one tab per section, built from the
// manifest (calculators.json, generated from wasm/calculators.jl); each calculator gets a
// form, and on every change of an input it calls its entries, the formulas of the package
// compiled to WebAssembly (one module per section, loaded when its tab is first opened), and
// writes their results. All the units and formulas are in Julia: this file only builds the
// page, calls the entries and formats the numbers. See "Calculators" in CONTRIBUTING.md.
(() => {
    "use strict";

    // the folder of the page, the manifest and the modules
    const DIR = new URL(".", document.currentScript.src);

    // WasmTarget's modules keep their strings in WebAssembly GC arrays; the host functions
    // that turn them into JavaScript strings (used in the messages of errors) call Dart's
    // small standalone helper, instantiated with the JS string builtins, as WasmTarget's
    // own runner and wasm/run.mjs do
    const HELPER =
        "AGFzbQEAAAABOQledwFeeAFebwFgA2MAf38BZG9gA29jAH8Bf2ADZAF/fwFkb2ADZAB/fwFkb2ADb2QAfwBgAAFkAgJHAg53YXNtOmpzLXN0cmluZxFmcm9tQ2hhckNvZGVBcnJheQADDndhc206anMtc3RyaW5nEWludG9DaGFyQ29kZUFycmF5AAQDBQQFBgcIB2AEFHN0cmluZ0Zyb21Bc2NpaUJ5dGVzAAIXc3RyaW5nRnJvbUNoYXJDb2RlQXJyYXkAAxVzdHJpbmdUb0NoYXJDb2RlQXJyYXkABBNlbXB0eUV4dGVyblJlZkFycmF5AAUKagRGAgF/AWQAIAIhA0EAIAL7BgAhBAJAA0AgA0F/aiEDIANBAEgNASAEIAMgACADIAFq+w0B+w4ADAALAAsgBEEAIAT7DxAACw0AIAAgASABIAJqEAALCwAgACABIAIQARoLBwBBAPsHAgs=";
    const OPTIONS = { builtins: ["js-string"], importedStringConstants: "" };

    const UNSUPPORTED =
        "These calculators run the formulas of BrewingFormulas compiled to WebAssembly, which " +
        "needs WebAssembly GC and the JavaScript string builtins: Chrome or Edge 130 or later, " +
        "Firefox 134 or later, or Safari 26.2 or later.";
    const NOT_LOADED = "The calculators could not be loaded.";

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

    // fetches a file of the page's folder
    async function fetchOk(name) {
        const r = await fetch(new URL(name, DIR));
        if (!r.ok) throw new Error(`${name}: ${r.status} ${r.statusText}`);
        return r;
    }

    // the exports of the module of a section, fetched and instantiated once
    const modules = new Map();
    function getModule(m, name, helper) {
        if (!modules.has(name)) {
            modules.set(name, fetchOk(m.modules[name].file)
                .then(r => r.arrayBuffer())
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

    const message = text => el("p", "calculator-message", text);

    // the label of an output, with its unit
    const withUnit = (label, unit) => unit ? `${label} (${unit})` : label;

    // a calculator: its form, its table of results, and the link to its docstring
    function calculator(m, section, spec, exports) {
        const box = el("section", "calculator");
        const head = el("div", "calculator-head");
        const link = el("a", "calculator-doc", spec.doc);
        link.href = `${m.docs}${section}/#BrewingFormulas.${spec.doc}`;
        link.title = "The documentation of this formula";
        head.append(el("h3", "calculator-title", spec.title), link);
        box.append(head);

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

        // the outputs: a column per output and a row per model (one row without models)
        const table = el("table", "calculator-outputs");
        const titles = el("tr");
        if (spec.models) titles.append(el("th", "", "Model"));
        spec.outputs.forEach(o => titles.append(el("th", "", withUnit(o.label, o.unit))));
        table.append(titles);
        const cells = spec.exports.map((row, i) => {
            const tr = el("tr");
            if (spec.models) tr.append(el("td", "calculator-model", spec.models[i]));
            const tds = row.map(() => el("td", "calculator-value"));
            tr.append(...tds);
            table.append(tr);
            return tds;
        });
        box.append(table);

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
        return box;
    }

    // the tabs: a bar of buttons and a panel per section, filled when first shown
    function build(root, m, helper) {
        const bar = el("nav", "calculator-tabs");
        bar.setAttribute("role", "tablist");
        const panels = new Map();
        for (const s of m.sections) {
            const button = el("button", "calculator-tab", s.title);
            Object.assign(button, { type: "button", id: `tab-${s.id}` });
            button.setAttribute("role", "tab");
            button.addEventListener("click", () => { location.hash = s.id; });
            bar.append(button);
            const panel = el("div", "calculator-panel");
            panel.setAttribute("role", "tabpanel");
            panel.setAttribute("aria-labelledby", button.id);
            panels.set(s.id, { section: s, button, panel, filled: false });
        }
        root.replaceChildren(bar, ...[...panels.values()].map(p => p.panel));

        function show(id) {
            const current = panels.get(id) ?? panels.values().next().value;
            for (const p of panels.values()) {
                p.button.setAttribute("aria-selected", String(p === current));
                p.panel.hidden = p !== current;
            }
            if (current.filled) return;
            current.filled = true;
            const s = current.section;
            current.panel.replaceChildren(message("Loading the calculators…"));
            getModule(m, s.id, helper)
                .then(exports => current.panel.replaceChildren(
                    ...s.calculators.map(id => calculator(m, s.id, m.calculators[id], exports))))
                .catch(e => {
                    console.error(e);
                    current.filled = false;
                    current.panel.replaceChildren(message(NOT_LOADED));
                });
        }
        addEventListener("hashchange", () => show(location.hash.slice(1)));
        show(location.hash.slice(1));
    }

    async function init() {
        const root = document.getElementById("calculators");
        const helper = makeHelper();
        if (helper === null) {
            root.replaceChildren(message(UNSUPPORTED));
            return;
        }
        try {
            const m = await (await fetchOk("calculators.json")).json();
            const built = document.getElementById("built");
            if (built) built.textContent = `BrewingFormulas ${m.version}` +
                (m.commit ? ` (commit ${m.commit})` : "");
            build(root, m, helper);
        } catch (e) {
            console.error(e);
            root.replaceChildren(message(NOT_LOADED));
        }
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", init);
    } else {
        init();
    }
})();
