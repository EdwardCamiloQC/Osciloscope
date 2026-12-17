#==================================================
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# COLORS
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#==================================================
NORMAL = \033[0m
BLACK = \033[0,30m
RED = \033[0;31m
GREEN = \033[0;32m
ORANGE = \033[0;33m
BLUE = \033[0;34m
PURPLE = \033[0;35m
CYAN = \033[0;36m
LIGHT_GRAY = \033[0;37m
DARK_GRAY = \033[1;30m
LIGHT_RED = \033[1;31m
LIGHT_GREEN = \033[1;32m
YELLOW = \033[1;33m
LIGHT_BLUE = \033[1;34m
LIGHT_PURPLE = \033[1;35m
LIGHT_CYAN = \033[1;36m
WHITE = \033[1;37m

#==================================================
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# DEFINITIONS
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#==================================================
BUILD_DIR := build
SRC_DIR = ./src
RELEASES_DIR = ./releases

VPATH =	$(SRC_DIR):\
		$(SRC_DIR)/domain/signals/:\
		$(SRC_DIR)/domain/VAOs/:\
		$(SRC_DIR)/domain/grids/:\
		$(SRC_DIR)/application/:\
		$(SRC_DIR)/infrastructure/:\
		$(SRC_DIR)/infrastructure/adapters/:\
		$(SRC_DIR)/frameworksAndDrivers/deviceInspector/:\
		$(SRC_DIR)/frameworksAndDrivers/gui/:\
		$(SRC_DIR)/frameworksAndDrivers/persistence/BBDD:\
		$(SRC_DIR)/frameworksAndDrivers/persistence/systemFile:\
		$(SRC_DIR)/frameworksAndDrivers/serialPort/:\
		$(SRC_DIR)/frameworksAndDrivers/shaderCompiler/:\
		$(SRC_DIR)/common/math/:\
		$(SRC_DIR)/common/dataStructures/:\
		$(SRC_DIR)/common/routes/:

PROJECT = $(notdir $(shell pwd))
VERSION = 3.0.2

OPENGL_TYPE ?= core
OPENGL_VERSION ?= 3_3

HOST_ARCH := $(shell dpkg --print-architecture)
SYSROOT = /
RUN_EXECUTABLE := $(BUILD_DIR)/$(PROJECT)
COMPILER := g++
DEBUGER := gdb

ARCH ?= $(HOST_ARCH)
INSPECTOR ?= none
CONSTRUCTION ?= debug
GTK ?= gtk4

VERSION_DIR = $(GTK)/$(OPENGL_TYPE)/$(OPENGL_VERSION)
PROJECT_VERSION = $(PROJECT)-v$(VERSION)-$(GTK)-OpenGL$(OPENGL_TYPE)-$(OPENGL_VERSION)-$(ARCH)

BIN_NAME := $(PROJECT)

PKG_DIR := ./pkg/$(VERSION_DIR)/$(ARCH)

DESKTOP_FILE_APP := packaging/applicationByGLCore.desktop.in

#==================================================
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# BUILD_DIR & EXECUTABLE
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#==================================================
ifeq ($(INSPECTOR), none)
	BUILD_DIR := $(BUILD_DIR)/$(INSPECTOR)/$(VERSION_DIR)
	RUN_EXECUTABLE := $(BUILD_DIR)/$(BIN_NAME) 1> ./logs/out.log 2> ./logs/error.log
else ifeq ($(INSPECTOR), asan)
	BUILD_DIR := $(BUILD_DIR)/$(INSPECTOR)/$(VERSION_DIR)
	RUN_EXECUTABLE := LSAN_OPTIONS=suppressions=lsan.supp $(BUILD_DIR)/$(BIN_NAME) 1> ./logs/out.log 2> ./logs/error.log
else ifeq ($(INSPECTOR), valgrind)
	BUILD_DIR := $(BUILD_DIR)/$(INSPECTOR)/$(VERSION_DIR)
	RUN_EXECUTABLE := valgrind --leak-check=full $(BUILD_DIR)/$(BIN_NAME) 1> ./logs/out.log 2> ./logs/error.log
else
	@echo -e "$(RED) Inspector erroneo. $(NORMAL)"
endif

#==================================================
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# COMPILER, DEBUGER, SYSROOT AND PKG_CONFIG_ENV (ARCHITECTURE)
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#==================================================
ifeq ($(ARCH), amd64)
	COMPILER = g++
	DEBUGER = gdb
	PKG_CONFIG_ENV = PKG_CONFIG_SYSROOT_DIR=$(SYSROOT) \
		PKG_CONFIG_LIBDIR=$(SYSROOT)/usr/lib/x86_64-linux-gnu/pkgconfig:$(SYSROOT)/usr/share/pkgconfig \
		PKG_CONFIG_PATH=""
else ifeq ($(ARCH), i386)
	COMPILER = i686-linux-gnu-g++
	DEBUGER = gdb -m32
	PKG_CONFIG_ENV = PKG_CONFIG_SYSROOT_DIR=$(SYSROOT) \
		PKG_CONFIG_LIBDIR=$(SYSROOT)/usr/lib/i386-linux-gnu/pkgconfig:$(SYSROOT)/usr/share/pkgconfig \
		PKG_CONFIG_PATH=""
else ifeq ($(ARCH), armhf)
	COMPILER = arm-linux-gnueabihf-g++
	DEBUGER = gdb-multiarch
	PKG_CONFIG_ENV = PKG_CONFIG_SYSROOT_DIR=$(SYSROOT) \
		PKG_CONFIG_LIBDIR=$(SYSROOT)/usr/lib/arm-linux-gnueabihf/pkgconfig:$(SYSROOT)/usr/share/pkgconfig \
		PKG_CONFIG_PATH=""
else ifeq ($(ARCH), arm64)
	COMPILER = aarch64-linux-gnu-g++
	DEBUGER = gdb-multiarch
	PKG_CONFIG_ENV = PKG_CONFIG_SYSROOT_DIR=$(SYSROOT) \
		PKG_CONFIG_LIBDIR=$(SYSROOT)/usr/lib/aarch64-linux-gnu/pkgconfig:$(SYSROOT)/usr/share/pkgconfig \
		PKG_CONFIG_PATH=""
else
	@echo -e "$(RED) Arquitectura incorrecta. $(NORMAL)"
endif

#==================================================
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# SOURCES
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#==================================================
SOURCES = $(wildcard $(SRC_DIR)/*.cpp)
SOURCES += $(wildcard $(SRC_DIR)/domain/*/*.cpp)
SOURCES += $(wildcard $(SRC_DIR)/application/*.cpp)
SOURCES += $(wildcard $(SRC_DIR)/infrastructure/*.cpp)
SOURCES += $(wildcard $(SRC_DIR)/infrastructure/*/*.cpp)
SOURCES += $(wildcard $(SRC_DIR)/frameworksAndDrivers/*/*.cpp)
SOURCES += $(wildcard $(SRC_DIR)/frameworksAndDrivers/*/*/*.cpp)
SOURCES += $(wildcard $(SRC_DIR)/common/*/*.cpp)

#==================================================
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# OBJECTS
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#==================================================
OBJECTS = $(addprefix $(BUILD_DIR)/, $(notdir $(SOURCES:.cpp=.o)))

#==================================================
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# CFLAGS, LDFLAGS AND INCLUDES
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#==================================================
CFLAGS = 	-fstack-protector-strong \
			-D_FORTIFY_SOURCE=2 \
			-std=c++17 \
			-MMD \
			-MP

FLAGS_LD =

INCLUDES = -I$(SRC_DIR)

LIBRARIES =

ifeq ($(OPENGL_TYPE), core)
	CFLAGS += -D_OPENGL_CORE_
	ifeq ($(OPENGL_VERSION), 4_6)
		CFLAGS += -D_OPENGL_4_6_ \
				-D_GLSL_4_60_
	else ifeq ($(OPENGL_VERSION), 4_5)
		CFLAGS += -D_OPENGL_4_5_ \
				-D_GLSL_4_50_
	else ifeq ($(OPENGL_VERSION), 4_4)
		CFLAGS += -D_OPENGL_4_4_ \
				-D_GLSL_4_40_
	else ifeq ($(OPENGL_VERSION), 4_3)
		CFLAGS += -D_OPENGL_4_3_ \
				-D_GLSL_4_30_
	else ifeq ($(OPENGL_VERSION), 4_2)
		CFLAGS += -D_OPENGL_4_2_ \
				-D_GLSL_4_20_
	else ifeq ($(OPENGL_VERSION), 4_1)
		CFLAGS += -D_OPENGL_4_1_ \
				-D_GLSL_4_10_
	else ifeq ($(OPENGL_VERSION), 4_0)
		CFLAGS += -D_OPENGL_4_0_ \
				-D_GLSL_4_00_
	else ifeq ($(OPENGL_VERSION), 3_3)
		CFLAGS += -D_OPENGL_3_3_ \
				-D_GLSL_3_30_
	else ifeq ($(OPENGL_VERSION), 3_2)
		CFLAGS += -D_OPENGL_3_2_ \
				-D_GLSL_1_50_
	else ifeq ($(OPENGL_VERSION), 3_1)
		CFLAGS += -D_OPENGL_3_1_ \
				-D_GLSL_1_40_
	else ifeq ($(OPENGL_VERSION), 3_0)
		CFLAGS += -D_OPENGL_3_0_ \
				-D_GLSL_1_30_
	else ifeq ($(OPENGL_VERSION), 2_1)
		CFLAGS += -D_OPENGL_2_1_ \
				-D_GLSL_1_20_
	else ifeq ($(OPENGL_VERSION), 2_0)
		CFLAGS += -D_OPENGL_2_0_ \
				-D_GLSL_1_10_
	else
		@echo -e "$(RED) Versión de OpenGL incorrecta. $(NORMAL)"
	endif
else ifeq ($(OPENGL_TYPE), es)
	CFLAGS += -D_OPENGL_ES_
	ifeq ($(OPENGL_VERSION), 3_2)
		CFLAGS += -D_OPENGL_3_2_ \
				-D_GLSL_3_20_
	else ifeq ($(OPENGL_VERSION), 3_1)
		CFLAGS += -D_OPENGL_3_1_ \
				-D_GLSL_3_10_
	else ifeq ($(OPENGL_VERSION), 3_0)
		CFLAGS += -D_OPENGL_3_0_ \
				-D_GLSL_3_00_
	else ifeq ($(OPENGL_VERSION), 2_0)
		CFLAGS += -D_OPENGL_2_0_ \
				-D_GLSL_1_00_
		DESKTOP_FILE_APP := packaging/applicationByGLES.desktop.in
	else
		@echo -e "$(RED) Versión de OpenGL incorrecta. $(NORMAL)"
	endif
else
	@echo -e "$(RED) Tipo de OpenGL incorrecto. $(NORMAL)"
endif

ifeq ($(CONSTRUCTION), debug)
	CFLAGS+= -c\
		-Wall \
		-Wextra \
		-Wpedantic \
		-Werror \
		-g \
		-O0 \
		-fno-omit-frame-pointer \
		-DRESOURCE_PATH=\"resources/\"
		ifeq ($(INSPECTOR), asan)
			CFLAGS += -fsanitize=address,undefined
			FLAGS_LD +=	-fsanitize=address,undefined
		endif
else ifeq ($(CONSTRUCTION), release)
	CFLAGS += -O2 \
		-pipe \
		-fPIC \
		-fvisibility=hidden \
		-fPIE \
		-Wformat \
		-Wformat-security \
		-DRESOURCE_PATH=\"/usr/share/$(PROJECT)/resources/\"
	FLAGS_LD +=	-Wl,-z,relro \
		-Wl,-z,now \
		-Wl,--as-needed \
		-pie \
		-Wl,-rpath,'$$ORIGIN/../lib'
else
	@echo -e "$(RED) Opción de compilación incorrecta. $(NORMAL)"
endif

ifeq ($(GTK), gtk3)
	CFLAGS += -D_GTK3_DEF_
	INCLUDES += $(shell $(PKG_CONFIG_ENV) pkg-config --cflags gtk+-3.0)
	LIBRARIES += $(shell $(PKG_CONFIG_ENV) pkg-config --libs gtk+-3.0)
	GTK_DEPENDENCY = libgtk-3-0
else ifeq ($(GTK), gtk4)
	CFLAGS += -D_GTK4_DEF_
	INCLUDES += $(shell $(PKG_CONFIG_ENV) pkg-config --cflags gtk4)
	LIBRARIES += $(shell $(PKG_CONFIG_ENV) pkg-config --libs gtk4)
	GTK_DEPENDENCY = libgtk-4-1
else
	$(error "Versión de GTK erronea")
endif

INCLUDES += $(shell $(PKG_CONFIG_ENV) pkg-config --cflags glib-2.0)
INCLUDES += -I/usr/include/libserial
INCLUDES += $(shell $(PKG_CONFIG_ENV) pkg-config --cflags libusb-1.0)

LIBRARIES += -lepoxy \
	-ludev \
	-lusb-1.0 \
	-lserial

#==================================================
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# CONSTRUCTION
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#==================================================
$(BUILD_DIR)/$(BIN_NAME): $(OBJECTS)
	@echo -e "$(LIGHT_CYAN)---------- START LINKING FOR $(PROJECT_VERSION) -----------\$(NORMAL)"
	$(COMPILER) -o $@ $^ $(FLAGS_LD) $(LIBRARIES)
	@echo -e "$(GREEN)"
	@cat ./resources/logos/logo.txt
	@cat ./resources/logos/msgCompile.txt
	@echo -e "CONSTRUCTION SUCCESS $(NORMAL)"

$(BUILD_DIR)/%.o: %.cpp | $(BUILD_DIR)
	@echo -e "$(LIGHT_CYAN)COMPILATION($(CONSTRUCTION)-$(ARCH)) -----> $(notdir $<)$(NORMAL)"
	$(COMPILER) $(CFLAGS) $(INCLUDES) $< -o $@

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

#==================================================
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# DEPENDENCIES
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#==================================================
DEP_FILES = $(OBJECTS:.o=.d)
-include $(DEP_FILES)

#==================================================
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# TAGS
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#==================================================
.PHONY: clean
clean:
	rm -rf ./build
	clear

ifeq ($(ARCH), $(HOST_ARCH))

.PHONY: runProject
runProject:
	clear
	$(RUN_EXECUTABLE)

.PHONY: debugProject
debugProject:
	clear
	$(DEBUGER) $(RUN_EXECUTABLE)

.PHONY: genDocs
genDocs:
	doxygen Doxyfile
	@cat ./resources/logos/logo.txt
	@cat ./resources/logos/msgDocs.txt

endif

.PHONY: construct
construct:
	@echo -e "$(LIGHT_CYAN)---------- START CONSTRUCTION FOR $(PROJECT_VERSION) -----------\$(NORMAL)"
	@mkdir -p $(BUILD_DIR)
	$(COMPILER) -o $(BUILD_DIR)/$(BIN_NAME) $(SOURCES) $(CFLAGS) $(FLAGS_LD) $(INCLUDES) $(LIBRARIES)
	@echo -e "$(GREEN)"
	@cat ./resources/logos/logo.txt
	@cat ./resources/logos/msgConstruction.txt
	@echo -e "CONSTRUCTION SUCCESS $(NORMAL)"

.PHONY: package
package:
	@echo -e "$(LIGHT_CYAN)---------- PACKAGING FOR $(PROJECT_VERSION) -----------\$(NORMAL)"

	@echo -e "$(ORANGE) Clean previous package\ $(NORMAL)"
	rm -rf $(PKG_DIR)

	@echo -e "$(ORANGE) Create directory structure\ $(NORMAL)"
	@mkdir -p $(PKG_DIR)/DEBIAN
	@mkdir -p $(PKG_DIR)/etc/$(PROJECT)
	@mkdir -p $(PKG_DIR)/usr/bin
	@mkdir -p $(PKG_DIR)/usr/lib/$(PROJECT)
	@mkdir -p $(PKG_DIR)/usr/share/applications
	@mkdir -p $(PKG_DIR)/usr/share/icons/hicolor/256x256/apps
	@mkdir -p $(PKG_DIR)/usr/share/$(PROJECT)/resources
	@mkdir -p $(RELEASES_DIR)/$(VERSION)

	@echo -e "$(ORANGE) Clean previous releases\ $(NORMAL)"
	rm -f $(RELEASES_DIR)/$(VERSION)/$(PROJECT_VERSION).deb

	@echo -e "$(ORANGE) Generate control \$(NORMAL)"
	sed \
		-e 's|@VERSION@|$(VERSION)|g' \
		-e 's|@ARCH@|$(ARCH)|g' \
		-e 's|@GTK_DEPENDENCY@|$(GTK_DEPENDENCY)|g' \
		packaging/control.in > $(PKG_DIR)/DEBIAN/control

	@echo -e "$(ORANGE) Copy configuration \$(NORMAL)"
	install -m 644 packaging/config.conf.in $(PKG_DIR)/etc/$(PROJECT)/$(PROJECT).conf

	@echo -e "$(ORANGE) Copy desktop entry \$(NORMAL)"
	install -m 644	$(DESKTOP_FILE_APP) $(PKG_DIR)/usr/share/applications/io.github.EdwardCamiloQC.Osciloscope.desktop

	@echo -e "$(ORANGE) Copy executable \$(NORMAL)"
	install -m 755 $(BUILD_DIR)/$(BIN_NAME) $(PKG_DIR)/usr/bin

	@echo -e "$(ORANGE) Copy resources \$(NORMAL)"
	@cp ./resources/logos/$(PROJECT).png $(PKG_DIR)/usr/share/icons/hicolor/256x256/apps/
	@cp -r ./resources/shaders $(PKG_DIR)/usr/share/$(PROJECT)/resources/
	@cp -r ./resources/styles $(PKG_DIR)/usr/share/$(PROJECT)/resources/

	@echo -e "$(ORANGE) Build Debian package \$(NORMAL)"
	dpkg-deb --root-owner-group -Zgzip --build $(PKG_DIR) $(RELEASES_DIR)/$(VERSION)/$(PROJECT_VERSION).deb

	@echo -e "$(GREEN)"
	@cat ./resources/logos/logo.txt
	@cat ./resources/logos/msgPackage.txt
	@echo -e "SUCCESSFUL PACKAGING $(NORMAL)"
