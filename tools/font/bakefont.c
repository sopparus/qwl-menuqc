// bakefont <ttf> <px> <cw> <ch> <ox> <oy>: the ASCII of a font at that size as the QWLeague client's qwl_text.c rasterises it (light hinting, coverage^0.78), a grid of
// 16 by 6 cells of cw by ch, a pen at (ox, oy) in each, its bytes to stdout; 2: a glyph has no clear border left
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <ft2build.h>
#include FT_FREETYPE_H
int main(int n, char **v)
{
	FT_Library l; FT_Face f; int px = atoi(v[2]), c, r, x, cw = atoi(v[3]), ch = atoi(v[4]), ox = atoi(v[5]), oy = atoi(v[6]), l0 = 0, r1 = 0, t1 = 0, b0 = 0; unsigned char *o, lut[256];
	if (FT_Init_FreeType(&l) || FT_New_Face(l, v[1], 0, &f) || FT_Set_Pixel_Sizes(f, 0, px)) return 1;
	for (c = 0; c < 256; c++) lut[c] = (unsigned char)(powf(c / 255.0f, 0.78f) * 255 + 0.5f);
	for (c = 32; c < 127; c++) {
		FT_GlyphSlot g = f->glyph; if (FT_Load_Char(f, c, FT_LOAD_RENDER | FT_LOAD_TARGET_LIGHT)) return 1;
		if (!g->bitmap.width) continue;
		if (g->bitmap_left < l0) l0 = g->bitmap_left;
		if (g->bitmap_left + (int)g->bitmap.width > r1) r1 = g->bitmap_left + g->bitmap.width;
		if (g->bitmap_top > t1) t1 = g->bitmap_top;
		if (g->bitmap_top - (int)g->bitmap.rows < b0) b0 = g->bitmap_top - g->bitmap.rows;
	}
	if (ox + l0 < 1 || oy - t1 < 1 || ox + r1 > cw - 1 || oy - b0 > ch - 1) return 2;
	o = calloc(cw * 16 * ch * 6, 1);
	for (c = 32; c < 127; c++) {
		FT_GlyphSlot g = f->glyph; int cx = (c % 16) * cw + ox, cy = (c / 16 - 2) * ch + oy; FT_Load_Char(f, c, FT_LOAD_RENDER | FT_LOAD_TARGET_LIGHT);
		for (r = 0; r < (int)g->bitmap.rows; r++) for (x = 0; x < (int)g->bitmap.width; x++) o[(cy - g->bitmap_top + r) * cw * 16 + cx + g->bitmap_left + x] = lut[g->bitmap.buffer[r * g->bitmap.pitch + x]];
	}
	fwrite(o, 1, cw * 16 * ch * 6, stdout); return 0;
}
