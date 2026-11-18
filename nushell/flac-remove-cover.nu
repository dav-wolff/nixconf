# Removes the embedded cover art from flac files.
def flac-remove-cover [...files: glob]: nothing -> nothing {
	let paths = $files | each --flatten {|f| glob --no-dir $f}
	$paths | each progress {|f|
		metaflac --remove --block-type=PICTURE,PADDING --dont-use-padding $f
		metaflac --remove-tag=COVERART --dont-use-padding $f
	} | ignore
}
