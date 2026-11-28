// Golden Days
// PoeticRainbow
// You are allowed to redistribute edited versions of this file (options.glsl)
#define GOLDEN_DAYS_OPTIONS_GLSL

// |----------------------------|
// | GOLDEN DAYS SHADER OPTIONS |
// |----------------------------|
// Toggle options by adding // before the #define lines
// This implementation is a work in progress.
// Options may not take effect on every version supported.

// Adds back the smoother spherical fog from before 1.7
#define OLD_FOG

// Adds the Blue Void in the lower sky in 26.4+
#define BLUE_VOID

// Darkens the ambient occlusion in 26.4+
#define DARKEN_AMBIENT_OCCLUSION

// Changes the color of the ambient lighting (base lighting, before sky and block light)
// Make sure only one of the following is selected since only one will be used.
// 
// Recreates the blue tint in darkness from very early LCE (<TU3)
// #define AMBIENT_LIGHT_TINT vec3(0.625, 0.625, 1.0)
// 
// Recreates the purple tint in darkness from Adventure Update dev screenshots
// #define AMBIENT_LIGHT_TINT vec3(1.0, 0.625, 1.0)