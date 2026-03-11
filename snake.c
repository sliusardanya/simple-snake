#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include <termios.h>
#include <fcntl.h>
#include <sys/select.h>

#define WIDTH 40
#define HEIGHT 20
#define MAX_SNAKE_LENGTH (WIDTH * HEIGHT)

typedef struct {
    int x;
    int y;
} Point;

typedef struct {
    Point body[MAX_SNAKE_LENGTH];
    int length;
    int dx;
    int dy;
} Snake;

typedef struct {
    Point pos;
} Food;

static struct termios orig_termios;

void disable_raw_mode(void) {
    tcsetattr(STDIN_FILENO, TCSAFLUSH, &orig_termios);
}

void enable_raw_mode(void) {
    tcgetattr(STDIN_FILENO, &orig_termios);
    atexit(disable_raw_mode);

    struct termios raw = orig_termios;
    raw.c_lflag &= ~(ECHO | ICANON);
    raw.c_cc[VMIN] = 0;
    raw.c_cc[VTIME] = 0;

    tcsetattr(STDIN_FILENO, TCSAFLUSH, &raw);
}

int kbhit(void) {
    struct timeval tv = {0, 0};
    fd_set fds;
    FD_ZERO(&fds);
    FD_SET(STDIN_FILENO, &fds);
    return select(STDIN_FILENO + 1, &fds, NULL, NULL, &tv);
}

void clear_screen(void) {
    printf("\033[2J\033[H");
    fflush(stdout);
}

void hide_cursor(void) {
    printf("\033[?25l");
    fflush(stdout);
}

void show_cursor(void) {
    printf("\033[?25h");
    fflush(stdout);
}

void init_snake(Snake *snake) {
    snake->length = 3;
    snake->dx = 1;
    snake->dy = 0;

    snake->body[0].x = WIDTH / 2;
    snake->body[0].y = HEIGHT / 2;
    snake->body[1].x = WIDTH / 2 - 1;
    snake->body[1].y = HEIGHT / 2;
    snake->body[2].x = WIDTH / 2 - 2;
    snake->body[2].y = HEIGHT / 2;
}

void spawn_food(Food *food, Snake *snake) {
    int valid;
    do {
        valid = 1;
        food->pos.x = 1 + rand() % (WIDTH - 2);
        food->pos.y = 1 + rand() % (HEIGHT - 2);

        for (int i = 0; i < snake->length; i++) {
            if (snake->body[i].x == food->pos.x && snake->body[i].y == food->pos.y) {
                valid = 0;
                break;
            }
        }
    } while (!valid);
}

void draw_border(void) {
    for (int x = 0; x < WIDTH + 2; x++) {
        printf("\033[%d;%dH#", 0, x);
        printf("\033[%d;%dH#", HEIGHT + 1, x);
    }
    for (int y = 0; y <= HEIGHT + 1; y++) {
        printf("\033[%d;%dH#", y, 0);
        printf("\033[%d;%dH#", y, WIDTH + 1);
    }
}

void draw(Snake *snake, Food *food, int score) {
    clear_screen();
    draw_border();

    printf("\033[%d;%dH@", food->pos.y + 1, food->pos.x + 1);

    for (int i = 0; i < snake->length; i++) {
        char ch = (i == 0) ? 'O' : 'o';
        printf("\033[%d;%dH%c", snake->body[i].y + 1, snake->body[i].x + 1, ch);
    }

    printf("\033[%d;1HScore: %d | Length: %d | Controls: WASD or Arrow Keys | Q to quit",
           HEIGHT + 3, score, snake->length);

    fflush(stdout);
}

int check_collision(Snake *snake) {
    Point head = snake->body[0];

    if (head.x < 0 || head.x >= WIDTH || head.y < 0 || head.y >= HEIGHT) {
        return 1;
    }

    for (int i = 1; i < snake->length; i++) {
        if (snake->body[i].x == head.x && snake->body[i].y == head.y) {
            return 1;
        }
    }

    return 0;
}

void move_snake(Snake *snake) {
    for (int i = snake->length - 1; i > 0; i--) {
        snake->body[i] = snake->body[i - 1];
    }

    snake->body[0].x += snake->dx;
    snake->body[0].y += snake->dy;
}

void handle_input(Snake *snake, int *running) {
    if (kbhit()) {
        char c = getchar();

        if (c == '\033') {
            getchar();
            c = getchar();
            switch (c) {
                case 'A':
                    if (snake->dy != 1) { snake->dx = 0; snake->dy = -1; }
                    break;
                case 'B':
                    if (snake->dy != -1) { snake->dx = 0; snake->dy = 1; }
                    break;
                case 'C':
                    if (snake->dx != -1) { snake->dx = 1; snake->dy = 0; }
                    break;
                case 'D':
                    if (snake->dx != 1) { snake->dx = -1; snake->dy = 0; }
                    break;
            }
        } else {
            switch (c) {
                case 'w':
                case 'W':
                    if (snake->dy != 1) { snake->dx = 0; snake->dy = -1; }
                    break;
                case 's':
                case 'S':
                    if (snake->dy != -1) { snake->dx = 0; snake->dy = 1; }
                    break;
                case 'd':
                case 'D':
                    if (snake->dx != -1) { snake->dx = 1; snake->dy = 0; }
                    break;
                case 'a':
                case 'A':
                    if (snake->dx != 1) { snake->dx = -1; snake->dy = 0; }
                    break;
                case 'q':
                case 'Q':
                    *running = 0;
                    break;
            }
        }
    }
}

int main(void) {
    srand(time(NULL));

    Snake snake;
    Food food;
    int score = 0;
    int running = 1;

    enable_raw_mode();
    hide_cursor();

    init_snake(&snake);
    spawn_food(&food, &snake);

    while (running) {
        draw(&snake, &food, score);
        handle_input(&snake, &running);

        move_snake(&snake);

        if (check_collision(&snake)) {
            break;
        }

        if (snake.body[0].x == food.pos.x && snake.body[0].y == food.pos.y) {
            score += 10;
            if (snake.length < MAX_SNAKE_LENGTH) {
                snake.body[snake.length] = snake.body[snake.length - 1];
                snake.length++;
            }
            spawn_food(&food, &snake);
        }

        usleep(100000);
    }

    clear_screen();
    show_cursor();
    printf("Game Over! Final Score: %d\n", score);

    return 0;
}
