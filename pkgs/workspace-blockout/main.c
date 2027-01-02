#define _GNU_SOURCE

#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>
#include <wayland-client.h>

#include "wlr-layer-shell-unstable-v1-client-protocol.h"

#ifndef NIRI_BIN
#define NIRI_BIN "niri"
#endif

#define LAYER_NAMESPACE "rashix-private-workspaces"
#define MAX_HIDDEN_WORKSPACES 16

static struct wl_display *display = NULL;
static struct wl_registry *registry = NULL;
static struct wl_compositor *compositor = NULL;
static struct wl_shm *shm = NULL;
static struct wl_output *output = NULL;
static struct zwlr_layer_shell_v1 *layer_shell = NULL;
static struct wl_surface *surface = NULL;
static struct zwlr_layer_surface_v1 *layer_surface = NULL;

static struct wl_buffer *buffer = NULL;
static struct wl_shm_pool *buffer_pool = NULL;
static void *buffer_data = NULL;
static size_t buffer_size = 0;
static int buffer_fd = -1;
static uint32_t buffer_width = 0;
static uint32_t buffer_height = 0;

static bool configured = false;
static uint32_t configured_width = 0;
static uint32_t configured_height = 0;
static bool wanted_shown = false;
static bool currently_shown = false;

static const char *hidden_names[MAX_HIDDEN_WORKSPACES];
static size_t hidden_name_count = 0;
static int32_t hidden_ids[MAX_HIDDEN_WORKSPACES];
static size_t hidden_id_count = 0;
static volatile sig_atomic_t running = 1;

static void signal_handler(int signum) {
  (void)signum;
  running = 0;
}

static void buffer_handle_release(void *data, struct wl_buffer *wl_buffer) {
  (void)data;
  (void)wl_buffer;
}

static const struct wl_buffer_listener buffer_listener = {
    .release = buffer_handle_release,
};

static bool create_buffer(uint32_t width, uint32_t height) {
  if (width == 0 || height == 0) {
    return false;
  }

  uint32_t stride = width * 4;
  size_t size = (size_t)stride * height;
  int fd = memfd_create("rashix-workspace-blockout", MFD_CLOEXEC);
  if (fd < 0) {
    perror("memfd_create");
    return false;
  }
  if (ftruncate(fd, (off_t)size) < 0) {
    perror("ftruncate");
    close(fd);
    return false;
  }
  void *data = mmap(NULL, size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
  if (data == MAP_FAILED) {
    perror("mmap");
    close(fd);
    return false;
  }
  memset(data, 0, size);

  struct wl_shm_pool *pool = wl_shm_create_pool(shm, fd, (int)size);
  if (pool == NULL) {
    munmap(data, size);
    close(fd);
    return false;
  }
  struct wl_buffer *new_buffer = wl_shm_pool_create_buffer(
      pool, 0, (int)width, (int)height, (int)stride, WL_SHM_FORMAT_ARGB8888);
  if (new_buffer == NULL) {
    wl_shm_pool_destroy(pool);
    munmap(data, size);
    close(fd);
    return false;
  }
  wl_buffer_add_listener(new_buffer, &buffer_listener, NULL);

  buffer = new_buffer;
  buffer_pool = pool;
  buffer_data = data;
  buffer_size = size;
  buffer_fd = fd;
  buffer_width = width;
  buffer_height = height;
  return true;
}

static void publish_surface(void) {
  if (!configured || surface == NULL) {
    return;
  }

  if (wanted_shown) {
    if (buffer == NULL || buffer_width != configured_width || buffer_height != configured_height) {
      if (!create_buffer(configured_width, configured_height)) {
        return;
      }
    }
    wl_surface_attach(surface, buffer, 0, 0);
    wl_surface_damage(surface, 0, 0, (int)configured_width, (int)configured_height);
    wl_surface_commit(surface);
    currently_shown = true;
  } else if (currently_shown) {
    wl_surface_attach(surface, NULL, 0, 0);
    wl_surface_commit(surface);
    currently_shown = false;
  }
}

static void apply_wanted_visibility(bool show) {
  if (wanted_shown == show) {
    return;
  }
  wanted_shown = show;
  publish_surface();
  if (display != NULL) {
    wl_display_flush(display);
  }
}

static void layer_surface_handle_configure(void *data, struct zwlr_layer_surface_v1 *layer_surf,
                                           uint32_t serial, uint32_t width, uint32_t height) {
  (void)data;
  zwlr_layer_surface_v1_ack_configure(layer_surf, serial);
  configured = true;
  configured_width = width;
  configured_height = height;
  publish_surface();
  if (display != NULL) {
    wl_display_flush(display);
  }
}

static void layer_surface_handle_closed(void *data, struct zwlr_layer_surface_v1 *layer_surf) {
  (void)data;
  (void)layer_surf;
  running = 0;
}

static const struct zwlr_layer_surface_v1_listener layer_surface_listener = {
    .configure = layer_surface_handle_configure,
    .closed = layer_surface_handle_closed,
};

static void registry_handle_global(void *data, struct wl_registry *reg, uint32_t name,
                                   const char *interface, uint32_t version) {
  (void)data;
  if (strcmp(interface, wl_compositor_interface.name) == 0) {
    uint32_t bind_version = version < 4 ? version : 4;
    compositor = wl_registry_bind(reg, name, &wl_compositor_interface, bind_version);
  } else if (strcmp(interface, wl_shm_interface.name) == 0) {
    shm = wl_registry_bind(reg, name, &wl_shm_interface, 1);
  } else if (strcmp(interface, wl_output_interface.name) == 0) {
    if (output == NULL) {
      uint32_t bind_version = version < 4 ? version : 4;
      output = wl_registry_bind(reg, name, &wl_output_interface, bind_version);
    }
  } else if (strcmp(interface, zwlr_layer_shell_v1_interface.name) == 0) {
    uint32_t bind_version = version < 4 ? version : 4;
    layer_shell = wl_registry_bind(reg, name, &zwlr_layer_shell_v1_interface, bind_version);
  }
}

static void registry_handle_global_remove(void *data, struct wl_registry *reg, uint32_t name) {
  (void)data;
  (void)reg;
  (void)name;
}

static const struct wl_registry_listener registry_listener = {
    .global = registry_handle_global,
    .global_remove = registry_handle_global_remove,
};

static void add_hidden_id(int32_t id) {
  for (size_t i = 0; i < hidden_id_count; i++) {
    if (hidden_ids[i] == id) {
      return;
    }
  }
  if (hidden_id_count < MAX_HIDDEN_WORKSPACES) {
    hidden_ids[hidden_id_count++] = id;
  }
}

static bool is_hidden_id(int32_t id) {
  for (size_t i = 0; i < hidden_id_count; i++) {
    if (hidden_ids[i] == id) {
      return true;
    }
  }
  return false;
}

static void parse_workspaces_changed(const char *line) {
  hidden_id_count = 0;
  bool hidden_focused = false;

  for (size_t n = 0; n < hidden_name_count; n++) {
    char needle[256];
    int written = snprintf(needle, sizeof(needle), "\"name\":\"%s\"", hidden_names[n]);
    if (written <= 0 || (size_t)written >= sizeof(needle)) {
      continue;
    }

    const char *pos = line;
    while ((pos = strstr(pos, needle)) != NULL) {
      const char *start = pos;
      while (start > line && *start != '{') {
        start--;
      }
      if (*start == '{') {
        const char *end = strchr(start, '}');
        if (end != NULL) {
          const char *id_key = strstr(start, "\"id\":");
          if (id_key != NULL && id_key < end) {
            int32_t id = (int32_t)strtol(id_key + 5, NULL, 10);
            add_hidden_id(id);
          }
          const char *focused_key = strstr(start, "\"is_focused\":true");
          if (focused_key != NULL && focused_key < end) {
            hidden_focused = true;
          }
        }
      }
      pos += strlen(needle);
    }
  }

  apply_wanted_visibility(hidden_focused);
}

static void handle_event_line(const char *line) {
  if (strstr(line, "\"WorkspacesChanged\"") != NULL) {
    parse_workspaces_changed(line);
  } else if (strstr(line, "\"WorkspaceActivated\"") != NULL) {
    const char *id_key = strstr(line, "\"id\":");
    const char *focused_key = strstr(line, "\"focused\":true");
    if (id_key != NULL && focused_key != NULL) {
      int32_t id = (int32_t)strtol(id_key + 5, NULL, 10);
      apply_wanted_visibility(is_hidden_id(id));
    }
  }
}

static pid_t start_event_stream(int *out_fd) {
  int pipefd[2];
  if (pipe(pipefd) < 0) {
    perror("pipe");
    return -1;
  }
  pid_t pid = fork();
  if (pid < 0) {
    perror("fork");
    close(pipefd[0]);
    close(pipefd[1]);
    return -1;
  }
  if (pid == 0) {
    close(pipefd[0]);
    if (dup2(pipefd[1], STDOUT_FILENO) < 0) {
      _exit(127);
    }
    close(pipefd[1]);
    execl(NIRI_BIN, "niri", "msg", "--json", "event-stream", (char *)NULL);
    _exit(127);
  }
  close(pipefd[1]);
  int flags = fcntl(pipefd[0], F_GETFL, 0);
  if (flags >= 0) {
    fcntl(pipefd[0], F_SETFL, flags | O_NONBLOCK);
  }
  *out_fd = pipefd[0];
  return pid;
}

static void setup_layer_surface(void) {
  if (compositor == NULL || shm == NULL || layer_shell == NULL || output == NULL) {
    fprintf(stderr, "rashix-workspace-blockout: missing required Wayland globals\n");
    exit(1);
  }

  surface = wl_compositor_create_surface(compositor);
  if (surface == NULL) {
    fprintf(stderr, "rashix-workspace-blockout: failed to create surface\n");
    exit(1);
  }

  struct wl_region *empty_region = wl_compositor_create_region(compositor);
  if (empty_region != NULL) {
    wl_surface_set_input_region(surface, empty_region);
    wl_region_destroy(empty_region);
  }

  layer_surface = zwlr_layer_shell_v1_get_layer_surface(
      layer_shell, surface, output, ZWLR_LAYER_SHELL_V1_LAYER_OVERLAY, LAYER_NAMESPACE);
  if (layer_surface == NULL) {
    fprintf(stderr, "rashix-workspace-blockout: failed to create layer surface\n");
    exit(1);
  }

  zwlr_layer_surface_v1_add_listener(layer_surface, &layer_surface_listener, NULL);
  zwlr_layer_surface_v1_set_size(layer_surface, 0, 0);
  zwlr_layer_surface_v1_set_anchor(layer_surface,
                                   ZWLR_LAYER_SURFACE_V1_ANCHOR_TOP |
                                       ZWLR_LAYER_SURFACE_V1_ANCHOR_BOTTOM |
                                       ZWLR_LAYER_SURFACE_V1_ANCHOR_LEFT |
                                       ZWLR_LAYER_SURFACE_V1_ANCHOR_RIGHT);
  zwlr_layer_surface_v1_set_exclusive_zone(layer_surface, 0);
  zwlr_layer_surface_v1_set_keyboard_interactivity(
      layer_surface, ZWLR_LAYER_SURFACE_V1_KEYBOARD_INTERACTIVITY_NONE);
  wl_surface_commit(surface);
  wl_display_flush(display);
}

int main(int argc, char **argv) {
  signal(SIGINT, signal_handler);
  signal(SIGTERM, signal_handler);
  signal(SIGPIPE, SIG_IGN);

  for (int i = 1; i < argc && hidden_name_count < MAX_HIDDEN_WORKSPACES; i++) {
    if (argv[i] != NULL && argv[i][0] != '\0') {
      hidden_names[hidden_name_count++] = argv[i];
    }
  }
  if (hidden_name_count == 0) {
    hidden_names[hidden_name_count++] = "chat";
  }

  display = wl_display_connect(NULL);
  if (display == NULL) {
    fprintf(stderr, "rashix-workspace-blockout: failed to connect to Wayland display\n");
    return 1;
  }

  registry = wl_display_get_registry(display);
  wl_registry_add_listener(registry, &registry_listener, NULL);
  wl_display_roundtrip(display);
  wl_display_roundtrip(display);
  setup_layer_surface();

  int event_fd = -1;
  pid_t stream_pid = start_event_stream(&event_fd);
  if (stream_pid < 0) {
    fprintf(stderr, "rashix-workspace-blockout: failed to start niri event stream\n");
    return 1;
  }

  char read_buf[65536];
  char line_buf[262144];
  size_t line_len = 0;
  bool discarding_line = false;
  bool stream_open = true;

  while (running) {
    while (wl_display_prepare_read(display) != 0) {
      wl_display_dispatch_pending(display);
    }
    wl_display_flush(display);

    struct pollfd fds[2];
    nfds_t nfds = 1;
    fds[0].fd = wl_display_get_fd(display);
    fds[0].events = POLLIN;
    fds[0].revents = 0;
    if (stream_open && event_fd >= 0) {
      fds[1].fd = event_fd;
      fds[1].events = POLLIN;
      fds[1].revents = 0;
      nfds = 2;
    }

    int ret = poll(fds, nfds, 200);
    if (ret < 0) {
      if (errno == EINTR) {
        wl_display_cancel_read(display);
        continue;
      }
      perror("poll");
      wl_display_cancel_read(display);
      break;
    }

    if (fds[0].revents & POLLIN) {
      if (wl_display_read_events(display) < 0) {
        perror("wl_display_read_events");
        break;
      }
    } else {
      wl_display_cancel_read(display);
    }
    wl_display_dispatch_pending(display);

    if (nfds == 2 && (fds[1].revents & (POLLIN | POLLHUP | POLLERR))) {
      for (;;) {
        ssize_t n = read(event_fd, read_buf, sizeof(read_buf));
        if (n > 0) {
          for (ssize_t i = 0; i < n; i++) {
            char c = read_buf[i];
            if (c == '\n') {
              if (!discarding_line) {
                line_buf[line_len] = '\0';
                handle_event_line(line_buf);
              }
              line_len = 0;
              discarding_line = false;
            } else if (!discarding_line) {
              if (line_len + 1 < sizeof(line_buf)) {
                line_buf[line_len++] = c;
              } else {
                discarding_line = true;
                line_len = 0;
              }
            }
          }
        } else if (n == 0) {
          stream_open = false;
          break;
        } else if (errno == EAGAIN || errno == EWOULDBLOCK) {
          break;
        } else if (errno == EINTR) {
          continue;
        } else {
          stream_open = false;
          break;
        }
      }
    }

    if (fds[0].revents & (POLLHUP | POLLERR)) {
      break;
    }
  }

  if (stream_pid > 0) {
    kill(stream_pid, SIGTERM);
    waitpid(stream_pid, NULL, 0);
  }
  if (event_fd >= 0) {
    close(event_fd);
  }
  if (buffer != NULL) {
    wl_buffer_destroy(buffer);
  }
  if (buffer_pool != NULL) {
    wl_shm_pool_destroy(buffer_pool);
  }
  if (buffer_data != NULL && buffer_size > 0) {
    munmap(buffer_data, buffer_size);
  }
  if (buffer_fd >= 0) {
    close(buffer_fd);
  }
  if (layer_surface != NULL) {
    zwlr_layer_surface_v1_destroy(layer_surface);
  }
  if (surface != NULL) {
    wl_surface_destroy(surface);
  }
  if (registry != NULL) {
    wl_registry_destroy(registry);
  }
  if (display != NULL) {
    wl_display_disconnect(display);
  }
  return 0;
}
