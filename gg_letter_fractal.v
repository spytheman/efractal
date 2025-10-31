@[has_globals]
module main

import gg
import math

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
const fg = u32(0xFF_FF_FF_FF)
const bg = u32(0xFF_10_10_10)

const nesting_level = 4
const size = esize(nesting_level)
const esizes = []int{len: 15, init: esize(index)}

__global bitmap &u32
__global simg = 0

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
	if prow < 0 || pcol < 0 || prow >= pheight || pcol >= pwidth {
		return false
	}
	if pattern[prow][pcol] == 0 {
		return false
	}
	return is_filled(row % s1, col % s1, level - 1)
}

fn on_frame(mut ctx gg.Context) {
	ctx.begin()
	for row in 0 .. size {
		dy := math.sin(f64(ctx.frame + row / 10) / 20) * 30
		for col in 0 .. size {
			dx := math.cos(f64(ctx.frame + col / 10) / 20) * 30 + dy
			v := if is_filled(int(row + dy), int(col + dx), nesting_level) {
				fg
			} else {
				bg
			}
			unsafe {
				*(bitmap + row * size + col) = v
			}
		}
	}

	mut istream_image := ctx.get_cached_image_by_idx(simg)
	istream_image.update_pixel_data(unsafe { &u8(bitmap) })
	wsize := gg.window_size()
	ctx.draw_image(0, 0, wsize.width, wsize.height, istream_image)
	ctx.end()
}

fn on_init(mut ctx gg.Context) {
	simg = ctx.new_streaming_image(size, size, 4, pixel_format: .rgba8)
}

fn main() {
	bitmap = unsafe { &u32(malloc(size * size * 4)) }
	gg.start(
		window_title: 'Letter fractals'
		bg_color:     gg.Color{0x10, 0x10, 0x10, 255}
		width:        size
		height:       size
		frame_fn:     on_frame
		init_fn:      on_init
	)
}
