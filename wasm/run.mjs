// Runs entries of a .wasm module built by run.jl: node run.mjs file.wasm calls.json
// calls.json is a list of [name, [arguments...]]; prints a JSON list with, for each call,
// its result, or null if it threw. The host functions are those of WasmTarget's standalone
// runtime, as in docs/src/assets/calculators.js.
import fs from "node:fs";

const [file, callsFile] = process.argv.slice(2);
const calls = JSON.parse(fs.readFileSync(callsFile, "utf8"));
const bytes = fs.readFileSync(file);
// the strings of the module are WasmGC arrays, which JavaScript can't read: the embedder's
// string functions call Dart's standalone array helper, a small module instantiated with
// the JS string builtins, as WasmTarget's own test runner does
const helper = new WebAssembly.Instance(new WebAssembly.Module(Buffer.from(
    "AGFzbQEAAAABOQledwFeeAFebwFgA2MAf38BZG9gA29jAH8Bf2ADZAF/fwFkb2ADZAB/fwFkb2ADb2QAfwBgAAFkAgJHAg53YXNtOmpzLXN0cmluZxFmcm9tQ2hhckNvZGVBcnJheQADDndhc206anMtc3RyaW5nEWludG9DaGFyQ29kZUFycmF5AAQDBQQFBgcIB2AEFHN0cmluZ0Zyb21Bc2NpaUJ5dGVzAAIXc3RyaW5nRnJvbUNoYXJDb2RlQXJyYXkAAxVzdHJpbmdUb0NoYXJDb2RlQXJyYXkABBNlbXB0eUV4dGVyblJlZkFycmF5AAUKagRGAgF/AWQAIAIhA0EAIAL7BgAhBAJAA0AgA0F/aiEDIANBAEgNASAEIAMgACADIAFq+w0B+w4ADAALAAsgBEEAIAT7DxAACw0AIAAgASABIAJqEAALCwAgACABIAIQARoLBwBBAPsHAgs=", "base64"), { builtins: ["js-string"] }), {});
const dart = {
    stackTraceGetCurrent: () => new Error().stack,
    stackTraceToString: (t) => String(t),
    stringFromAsciiBytes: (a, s, l) => helper.exports.stringFromAsciiBytes(a, s, l),
    stringFromCharCodeArray: (a, s, l) => helper.exports.stringFromCharCodeArray(a, s, l),
    print: (l) => console.error(String(l)),
};
const { instance } = await WebAssembly.instantiate(bytes, { dart },
    { builtins: ["js-string"], importedStringConstants: "" });
const results = calls.map(([name, args]) => {
    try { return instance.exports[name](...args); } catch (e) { return null; }
});
// non-finite numbers have no JSON form: write them as strings
console.log(JSON.stringify(results.map(r => (r === null || Number.isFinite(r)) ? r : String(r))));
