// One clear line for every check that fails; `return finish("name")` ends main().
#pragma once
#include <stdio.h>
#include <string.h>
static int failures, checks;
#define CHECK(x) do { checks++; if (!(x)) { failures++; printf("FAIL %s line %d: %s\n", strrchr("/" __FILE__, '/') + 1, __LINE__, #x); } } while (0)
#define SAME(text, want) do { const char *is = (text); checks++; if (strcmp(is, (want))) { failures++; printf("FAIL %s line %d: \"%s\" instead of \"%s\"\n", strrchr("/" __FILE__, '/') + 1, __LINE__, is, (want)); } } while (0)
static inline int finish(const char *name) { printf("%s: %d checks, %d failed\n", name, checks, failures); return failures != 0; }
