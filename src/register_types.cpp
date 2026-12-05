#include "register_types.h"
#include "amiga_emulator.h"
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/godot.hpp>

namespace godot {

void initialize_amiga_module(ModuleInitializationLevel p_level) {
    if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
        return;
    }
    ClassDB::register_class<AmigaEmulator>();
}

void uninitialize_amiga_module(ModuleInitializationLevel p_level) {
    if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
        return;
    }
}

} // namespace godot

extern "C" {
// DER OFFIZIELLE EXPORT-FIX FÜR MODERNES GDEXTENSION
GDE_EXPORT GDExtensionBool amiga_library_init(GDExtensionInterfaceGetProcAddress p_get_proc_address, const GDExtensionClassLibraryPtr p_library, GDExtensionInitialization *r_initialization) {
    godot::GDExtensionBinding::InitObject init_obj(p_get_proc_address, p_library, r_initialization);
    
    init_obj.register_initializer(godot::initialize_amiga_module);
    init_obj.register_terminator(godot::uninitialize_amiga_module);
    init_obj.set_minimum_library_initialization_level(godot::MODULE_INITIALIZATION_LEVEL_SCENE);
    
    return init_obj.init();
}
}
