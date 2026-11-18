# Creates a temporary file of the given input and returns its name.
@example "diff A and B" {diff ("A" | tmpf) ("B" | tmpf)}
def tmpf []: [
	string -> string
	binary -> string
] {
	let file = (mktemp)
	$in | save -f $file
	$file
}
