// Stand-in for the hooking library: test.m remembers what a fix wants to replace.
#pragma once
void MSHookFunction(void *symbol, void *replace, void **result);
