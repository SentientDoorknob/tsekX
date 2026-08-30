CC_LINUX = gcc
CC_WINDOWS = x86_64-w64-mingw32-gcc

CFLAGS = -Isrc -Ilibs -MMD -MP
CFLAGS_DEBUG = -g -O0 -DTSEKX_DEBUG

CFLAGS_LINUX = -Iopenssl/openssl-0.9.8k/include -fPIC
CFLAGS_WINDOWS =

LDFLAGS_LINUX = -lX11 -lc -lGL -lm -Lopenssl/openssl-0.9.8k/ -lssl -lcrypto -lXi 
LDFLAGS_WINDOWS = -lopengl32 -lgdi32 -lwinmm -lws2_32 -lsecur32 -lcrypt32

SRC_COMMON = src/tsekI.c src/tsekG.c src/tsekF.c src/tsekM.c libs/glad.c 
SRC_WINDOWS_PLATFORM = src/windows/tsekW.c 
SRC_LINUX_PLATFORM = src/linux/tsekL.c 

SRC_WINDOWS = $(SRC_COMMON) $(SRC_WINDOWS_PLATFORM)
SRC_LINUX = $(SRC_COMMON) $(SRC_LINUX_PLATFORM)

LINUX_RELEASE_DIR = build/linux/release
LINUX_DEBUG_DIR = build/linux/debug
WINDOWS_RELEASE_DIR = build/windows/release
WINDOWS_DEBUG_DIR = build/windows/debug 

LINUX_RELEASE_OBJS = $(patsubst %.c,$(LINUX_RELEASE_DIR)/%.o,$(SRC_LINUX))
LINUX_DEBUG_OBJS = $(patsubst %.c,$(LINUX_DEBUG_DIR)/%.o,$(SRC_LINUX))
WINDOWS_RELEASE_OBJS = $(patsubst %.c,$(WINDOWS_RELEASE_DIR)/%.o,$(SRC_WINDOWS))
WINDOWS_DEBUG_OBJS = $(patsubst %.c,$(WINDOWS_DEBUG_DIR)/%.o,$(SRC_WINDOWS))

LINUX_RELEASE_LIB = $(LINUX_RELEASE_DIR)/libtsek.so
LINUX_DEBUG_LIB   = $(LINUX_DEBUG_DIR)/libtsek-debug.so

WINDOWS_RELEASE_LIB = $(WINDOWS_RELEASE_DIR)/tsek.lib
WINDOWS_DEBUG_LIB   = $(WINDOWS_DEBUG_DIR)/tsek-debug.lib
WINDOWS_RELEASE_DLL = $(WINDOWS_RELEASE_DIR)/tsek.dll
WINDOWS_DEBUG_DLL   = $(WINDOWS_DEBUG_DIR)/tsek-debug.dll

LINUX_RELEASE_TEST = $(LINUX_RELEASE_DIR)/test
LINUX_DEBUG_TEST = $(LINUX_DEBUG_DIR)/test
WINDOWS_RELEASE_TEST = $(WINDOWS_RELEASE_DIR)/test.exe
WINDOWS_DEBUG_TEST = $(WINDOWS_DEBUG_DIR)/test.exe

.PHONY: linux linux-debug windows windows-debug

linux: $(LINUX_RELEASE_LIB) #$(LINUX_RELEASE_TEST)

linux-debug: $(LINUX_DEBUG_LIB) #$(LINUX_DEBUG_TEST)

windows: $(WINDOWS_RELEASE_DLL) #$(WINDOWS_RELEASE_LIB) $(WINDOWS_RELEASE_TEST)

windows-debug: $(WINDOWS_DEBUG_DLL) $(WINDOWS_DEBUG_LIB) #$(WINDOWS_DEBUG_TEST)

$(LINUX_RELEASE_LIB): $(LINUX_RELEASE_OBJS)
	$(CC_LINUX) -shared -o $@ $^ $(LDFLAGS_LINUX)

$(LINUX_DEBUG_LIB): $(LINUX_DEBUG_OBJS)
	$(CC_LINUX) -shared -o $@ $^ $(LDFLAGS_LINUX)

$(LINUX_RELEASE_OBJS): $(LINUX_RELEASE_DIR)/%.o: %.c
	mkdir -p $(dir $@)
	$(CC_LINUX) $(CFLAGS) $(CFLAGS_LINUX) -c $< -o $@

$(LINUX_DEBUG_OBJS): $(LINUX_DEBUG_DIR)/%.o: %.c
	mkdir -p $(dir $@)
	$(CC_LINUX) $(CFLAGS) $(CFLAGS_DEBUG) $(CFLAGS_LINUX) -c $< -o $@


$(WINDOWS_RELEASE_LIB): $(WINDOWS_RELEASE_DLL)
$(WINDOWS_DEBUG_LIB): $(WINDOWS_DEBUG_DLL)

$(WINDOWS_RELEASE_DLL): $(WINDOWS_RELEASE_OBJS)
	mkdir -p $(dir $@)
	$(CC_WINDOWS) -shared -o $@ $^ $(LDFLAGS_WINDOWS) -Wl,--out-implib,$(WINDOWS_RELEASE_LIB)

$(WINDOWS_DEBUG_DLL): $(WINDOWS_DEBUG_OBJS)
	mkdir -p $(dir $@)
	$(CC_WINDOWS) -shared -o $@ $^ $(LDFLAGS_WINDOWS) -Wl,--out-implib,$(WINDOWS_DEBUG_LIB)

$(WINDOWS_RELEASE_OBJS): $(WINDOWS_RELEASE_DIR)/%.o: %.c
	mkdir -p $(dir $@)
	$(CC_WINDOWS) $(CFLAGS) $(CFLAGS_WINDOWS) -c $< -o $@

$(WINDOWS_DEBUG_OBJS): $(WINDOWS_DEBUG_DIR)/%.o: %.c
	mkdir -p $(dir $@)
	$(CC_WINDOWS) $(CFLAGS) $(CFLAGS_DEBUG) $(CFLAGS_WINDOWS) -c $< -o $@

-include $(LINUX_RELEASE_OBJS:.o=.d)
-include $(LINUX_DEBUG_OBJS:.o=.d)
-include $(WINDOWS_RELEASE_OBJS:.o=.d)
-include $(WINDOWS_DEBUG_OBJS:.o=.d)
