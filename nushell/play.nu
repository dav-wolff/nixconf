# Opens the given file in mpv in a background job.
def play [
	file: string
]: nothing -> nothing {
	job spawn {mpv $file} | ignore
}
