#define VGA_BLACK 0

#define VGA_GREEN 2

#define VGA_LIGHT_GREY 7


volatile unsigned short *vga_buffer = (unsigned short *)0xB8000;

const int VGA_WIDTH = 80;

const int VGA_HEIGHT = 25;

int vga_index = 0;


void clear_screen() {

  for (int i = 0; i < VGA_WIDTH * VGA_HEIGHT; i++) {

    vga_buffer[i] = (VGA_LIGHT_GREY << 8) | ' ';

  }

  vga_index = 0;

}


void print_string(const char *str, unsigned char color) {

  for (int i = 0; str[i] != '\0'; i++) {

    if (str[i] == '\n') {

      vga_index = (vga_index + VGA_WIDTH) / VGA_WIDTH * VGA_WIDTH;

    } else {

      vga_buffer[vga_index++] = (color << 8) | str[i];

    }

  }

}


void kernel_main() {

  clear_screen();

  print_string("NanoOS v0.1 Booted Successfully!\n", VGA_GREEN);

  print_string("> ", VGA_LIGHT_GREY);

  while (1) {}

}
