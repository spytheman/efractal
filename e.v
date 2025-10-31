const pixel = 'e'
const pattern = [
	[1, 1, 1]!,
	[1, 0, 0]!,
	[1, 1, 1]!,
	[1, 0, 0]!,
	[1, 1, 1]!,
]!
const pheight = pattern.len
const pwidth = pattern[0].len
const pdim = int_max(pwidth, pheight)
const esizes = []int{len: 14, init: esize(index)}

fn esize(level int) int {
	return if level == 0 {
		1
	} else {
		pdim * esize(level - 1)
	}
}

@[direct_array_access]
fn is_filled(row int, col int, level int) bool {
	if level == 0 {
		return true
	}
	s1 := esizes[level - 1]
	prow, pcol := row / s1, col / s1
	if prow >= pheight || pcol >= pwidth {
		return false
	}
	if pattern[prow][pcol] == 0 {
		return false
	}
	return is_filled(row % s1, col % s1, level - 1)
}

fn main() {
	nesting_level := arguments()[1] or { '3' }.int()
	size := esizes[nesting_level]
	for row in 0 .. size {
		for col in 0 .. size {
			if is_filled(row, col, nesting_level) {
				print(pixel)
			} else {
				print(' ')
			}
		}
		println('')
	}
	dump(nesting_level)
	dump(size)
}
