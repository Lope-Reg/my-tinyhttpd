# My TinyHTTPD Makefile
# 完整功能的 C 项目构建配置

# 工具和编译器
CC = gcc
AR = ar
MKDIR = mkdir -p
RM = rm -rf

# 编译选项
CFLAGS = -Wall -Wextra -std=c99 -pedantic -g -I$(INCDIR)
CFLAGS_RELEASE = -O2 -DNDEBUG
CFLAGS_DEBUG = -O0 -DDEBUG -fsanitize=address

# 链接选项
LDFLAGS = 
LDFLAGS_DEBUG = -fsanitize=address
LIBS = -lpthread

# 目录结构
SRCDIR = src
INCDIR = include
BUILDDIR = build
OBJDIR = $(BUILDDIR)/obj
BINDIR = $(BUILDDIR)/bin
LIBDIR = lib
TESTDIR = test
DOCDIR = doc

# 目标文件
TARGET = $(BINDIR)/myhttpd

# 自动查找源文件
SOURCES = $(wildcard $(SRCDIR)/*.c)
OBJECTS = $(SOURCES:$(SRCDIR)/%.c=$(OBJDIR)/%.o)

# 测试文件
TESTSOURCES = $(wildcard $(TESTDIR)/*.c)
TESTTARGET = $(BINDIR)/test_runner

# 默认目标
all: release

# 调试版本
debug: CFLAGS += $(CFLAGS_DEBUG)
debug: LDFLAGS += $(LDFLAGS_DEBUG)
debug: $(TARGET)

# 发布版本
release: CFLAGS += $(CFLAGS_RELEASE)
release: $(TARGET)

# 创建目录结构
$(OBJDIR) $(BINDIR):
	$(MKDIR) $@

# 链接可执行文件
$(TARGET): $(OBJDIR) $(BINDIR) $(OBJECTS)
	$(CC) $(OBJECTS) -o $@ $(LDFLAGS) $(LIBS)
	@echo "🚀 构建成功: $(TARGET)"

# 编译源文件
$(OBJDIR)/%.o: $(SRCDIR)/%.c
	$(CC) $(CFLAGS) -c $< -o $@

# 构建测试
test: $(TESTTARGET)
	@echo "🧪 运行测试..."
	./$(TESTTARGET)

$(TESTTARGET): $(OBJDIR) $(BINDIR) $(filter-out $(OBJDIR)/main.o, $(OBJECTS))
	$(CC) $(TESTSOURCES) $(filter-out $(OBJDIR)/main.o, $(OBJECTS)) -o $@ $(LDFLAGS) $(LIBS)

# 清理
clean:
	$(RM) $(BUILDDIR)
	@echo "🧹 清理完成"

# 彻底清理（包括备份文件等）
distclean: clean
	$(RM) *.tar.gz
	find . -name "*~" -delete
	find . -name "*.bak" -delete
	@echo "🧹 彻底清理完成"

# 安装
install: release
	sudo cp $(TARGET) /usr/local/bin/
	@echo "📦 安装完成"

# 打包源代码
dist: clean
	tar czf mytinyhttpd-$$(date +%Y%m%d).tar.gz .
	@echo "📦 打包完成"

# 生成文档（需要 doxygen）
doc:
	doxygen Doxyfile 2>/dev/null || echo "请先安装 doxygen"
	@echo "📚 文档生成完成"

# 代码检查
check:
	@echo "🔍 代码检查..."
	-cppcheck --enable=all --inconclusive -I $(INCDIR) $(SRCDIR) 2> cppcheck.log
	@echo "检查结果保存在 cppcheck.log"

# 显示项目信息
info:
	@echo "📊 项目信息:"
	@echo "  源文件: $(SOURCES)"
	@echo "  目标文件: $(OBJECTS)"
	@echo "  最终目标: $(TARGET)"
	@echo "  编译器: $(CC)"
	@echo "  编译选项: $(CFLAGS)"

# 显示帮助
help:
	@echo "📖 My TinyHTTPD 构建系统"
	@echo ""
	@echo "可用命令:"
	@echo "  make all        - 构建发布版本 (默认)"
	@echo "  make debug      - 构建调试版本 (带内存检查)"
	@echo "  make release    - 构建发布版本"
	@echo "  make test       - 构建并运行测试"
	@echo "  make clean      - 清理构建文件"
	@echo "  make distclean  - 彻底清理"
	@echo "  make install    - 安装到系统"
	@echo "  make dist       - 打包源代码"
	@echo "  make doc        - 生成文档"
	@echo "  make check      - 代码静态检查"
	@echo "  make info       - 显示项目信息"
	@echo "  make help       - 显示此帮助"

# 伪目标声明
.PHONY: all debug release clean distclean install dist doc check info help test