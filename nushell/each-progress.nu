# Run a closure for each row, displaying the progress and returning the results.
def "each progress" [
	closure: closure # The closure to run
]:  list -> list {
	let total = $in | length;
	
	def print-progress [index: int] {
		let count = $"($index)/($total)"
		let bar_width = (term size).columns - 3 - ($count | str length)
		let bar_progress = if $total > 0 {
			$index * $bar_width / $total | math floor
		} else {
			$bar_width
		}
		let bar = if ($bar_width > 0) {
			'' | fill --width $bar_progress --character '━' | fill --width $bar_width
		} else {
			''
		}
		print -n $"(ansi cursor_off)($count) (ansi green)[(ansi blue_bold)($bar)(ansi green)](ansi reset)"
	}
	
	$in | enumerate | each {|value|
		print -n "\e[2K\r" # clear line
		print $value.item
		print-progress $value.index
		do $closure $value.item
	}
	
	print -n "\e[2K\r" # clear line
	print-progress $total
}
