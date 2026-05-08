//@ts-expect-error
import { readFile } from "node:fs/promises";

const doBench = false;

const test = async () => {
	/** @type {string} */
	const wasm = "./isleap.wasm";

	const pbytes = readFile(wasm);
	const pwasm = pbytes.then(WebAssembly.instantiate);

	const { instance } = await pwasm;
	const { exports } = instance;
	const { isleap } = exports;

	for (let i = 1; i <= 9999; i++) {
		/** @type {number} */
		const leap = isleap(i);

		console.info(`${i}:${leap}`);
	}
};

const bench = async () => {
	/** @type {string} */
	const wasm = "./isleap.wasm";

	const pbytes = readFile(wasm);
	const pwasm = pbytes.then(WebAssembly.instantiate);

	const { instance } = await pwasm;
	const { exports } = instance;
	const { isleap } = exports;

	const bmax = 131072;
	const started = Date.now();
	let tot = 0;
	for (let b = 0; b <= bmax; b++) {
		for (let i = 1; i <= 9999; i++) {
			/** @type {number} */
			const leap = isleap(i);

			tot += leap;
		}
	}
	const elapsed = Date.now() - started;
	console.info(`elapsed: ${elapsed}`);
	console.info(`loops/ms: ${(bmax * 9999) / elapsed}`);
	console.info(tot);
};

if (doBench) bench();
if (!doBench) test();
