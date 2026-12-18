{
	lib,
	unindent,
	writeTextFile,
	nushell,
}:

name: dependencies: text:
writeTextFile {
	inherit name;
	executable = true;
	text = unindent ''
		#!${lib.getExe nushell}
		$env.PATH = $env.PATH | prepend [${lib.concatMapStringsSep
			" "
			(dependency: "'${dependency}'")
			dependencies
		}]
		${unindent text}
	'';
	
	checkPhase = ''
		${lib.getExe nushell} -c "nu-check --debug $target"
	'';
}
