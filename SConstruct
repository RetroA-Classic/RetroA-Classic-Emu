#!/usr/bin/env python
import os
import sys

# Lädt das Environment der Godot-Bindings
base_env = SConscript("godot-cpp/SConstruct")

# Wir klonen das Environment für unser eigenes Modul
env = base_env.Clone()
env.Append(CPPPATH=["src"])

explicit_sources = [
    "src/amiga_emulator.cpp",
    "src/register_types.cpp"
]

# Wir bauen Shared Libraries (.so) für beide Plattformen
# Der Suffix wird von Godot-CPP automatisch je nach Plattform/Target gesetzt
if env["platform"] == "android":
    env.Append(LINKFLAGS=["-static-libstdc++"])

library = env.SharedLibrary(
    target="godot_project/bin/amiga_emulator",
    source=explicit_sources
)

# WICHTIG: Zwingt SCons, diese Library standardmäßig zu bauen!
Default(library)

