// Golden Days
// PoeticRainbow

// -------------------
// |     TERRAIN     |
// -------------------
// used in 1.21.11+ to remove the smooth edges of pixels on the inside of faces, just like old
vec4 goldenDaysTexture(sampler2D source, vec2 uv, vec2 pixelSize) {
    return texture(source, (floor(uv * pixelSize) + 0.5) / pixelSize);
}

// -------------------
// |      LIGHT      |
// -------------------
vec3 goldenDaysLight(float light_level, float ambient) {
    // level range [0, 1], ambient range [0, 1]
    float darkness = 1.0 - light_level;
    float light = (1.0 - darkness) / (darkness * 3.0 + 1.0);
    #ifdef AMBIENT_LIGHT_TINT
    vec3 ambient_light = ambient * AMBIENT_LIGHT_TINT;
    return vec3(light) * (1.0 - ambient_light) + ambient_light;
    #else
    // BETA 1.7.3
    return vec3(light * (1.0 - ambient) + ambient);
    #endif
}

// -------------------
// |       FOG       |
// -------------------
float goldenDaysLinearFogFactor(float vertexDistance, float fogEnd) {
    float fogStart = fogEnd * 0.25; // todo: for overworld, 0 for nether/end
    if(vertexDistance <= fogStart) {
        return 0.0;
    } else if(vertexDistance >= fogEnd) {
        return 1.0;
    }
    return clamp((vertexDistance - fogStart) / (fogEnd - fogStart), 0.0, 1.0);
}

float goldenDaysNetherFogFactor(float vertexDistance, float fogEnd) {
    float fogStart = 0.0; // 0 for nether/end
    if(vertexDistance <= fogStart) {
        return 0.0;
    } else if(vertexDistance >= fogEnd) {
        return 1.0;
    }
    return clamp((vertexDistance - fogStart) / (fogEnd - fogStart), 0.0, 1.0);
}

float goldenDaysExpFogFactor(float vertexDistance, float density) {
    return 1.0 - clamp(exp(-density * vertexDistance), 0.0, 1.0);
}

vec4 goldenDaysApplyFog(vec4 color, float vertexDistance, float renderDistance, float environmentStart, float environmentEnd, vec4 fogColor) {
    if(fogColor.a <= 0.0)
        return color;

    float factor = 0.0;
    if(environmentEnd > 96.0) {
        // OVERWORLD / DEFAULT FOG
        factor = goldenDaysLinearFogFactor(vertexDistance, renderDistance);
    } else if(environmentEnd == 96.0 && environmentStart == 10) {
        // NETHER FOG
        factor = goldenDaysNetherFogFactor(vertexDistance, renderDistance);
    } else if(environmentEnd == 96.0 && environmentStart == 0) {
        // BOSS FOG IN THE END
        factor = goldenDaysLinearFogFactor(vertexDistance, renderDistance);
    } else {
        // THICK FOG, LIQUID FOG
        // lava fog color (0.6, 0.1, 0)
        bool inLava = fogColor.r >= 0.6 && fogColor.g <= 0.1 && fogColor.b == 0.0;
        float density = inLava ? 2.0 : 0.1; // inLava ? 2.0 : (inWater ? 0.1 : 1.0);
        factor = goldenDaysExpFogFactor(vertexDistance, density);
    }

    return vec4(mix(color.rgb, fogColor.rgb, factor), color.a);
}

// -------------------
// |     SKY FOG     |
// -------------------
float goldenDaysLinearSkyFogFactor(float vertexDistance, float fogEnd) {
    if(fogEnd <= 64.0)
        return 1.0; // no sky renders on short or tiny in beta
    float fogStart = 0.0;
    fogEnd = fogEnd * 0.8;
    if(vertexDistance <= fogStart) {
        return 0.0;
    } else if(vertexDistance >= fogEnd) {
        return 1.0;
    }
    return clamp((vertexDistance - fogStart) / (fogEnd - fogStart), 0.0, 1.0);
}

vec4 goldenDaysApplySkyFog(vec4 color, float vertexDistance, float renderDistance, float environmentDistance, vec4 fogColor) {
    if(fogColor.a <= 0.0)
        return color;
    float factor = goldenDaysLinearSkyFogFactor(vertexDistance, min(renderDistance, environmentDistance));
    return vec4(mix(color.rgb, fogColor.rgb, factor), color.a);
}

// -------------------
// |      INFO       |
// -------------------
// all references are with Nostalgia mappings on b1.7.3
// fog mode = inLiquid ? GL_EXP : GL_LINEAR;
// GL_LINEAR f = (end - distance) / (end - start)
// GL_EXP f = e^(-density * distance)

// renderDistance = 256 >> [0, 1, 2, 3];
// far = 256 (16 chunks)
// normal = 128 (8 chunks)
// short = 64 (4 chunks)
// tiny = 32 (2 chunks)

// SKY on normal or far (literally no sky renders on short or tiny, GameRenderer @ line 498)
// fog start = 0.0
// fog end = renderDistance * 0.8
// TERRAIN (GameRenderer @ lines 936-950)
// fog start = renderDistance * (isOverworld ? 0.25 : 0.0)
// fog end = renderDistance

// fog density = inLava ? 2.0 : (inWater ? 0.1 : 1.0);
// from khronos docs https://registry.khronos.org/OpenGL-Refpages/gl2.1/xhtml/glFog.xml
// GL_FOG_DENSITY
//      params is a single integer or floating-point value that specifies density,
//      the fog density used in both exponential fog equations. Only nonnegative
//      densities are accepted. The initial fog density is 1. 

// fog environments
// nether
//      environmentalStart = 10
//      environmentalEnd = 96
// thick fog in spectator (lava, powdered snow)
//      environmentalStart = -8.0
//      environmentalEnd = renderDistance * 0.5
// lava with fire resistance
//      environmentalStart = 0.0
//      environmentalEnd = 5.0
// lava
//      environmentalStart = 0.25
//      environmentalEnd = 1.0
// water
//      environmentalStart = -8.0
//      environmentalEnd = 96.0 * [player.getWaterVision(), 0.25]
// powdered snow 
//      environmentalStart = 0.0
//      environmentalEnd = 2.0
// blindness
//      environmentalStart = [5.0, renderDistance] * 0.25
//      environmentalEnd = [5.0, renderDistance]
// darkness
//      environmentalStart = [15.0, renderDistance] * 0.75
//      environmentalEnd = [15.0, renderDistance]
// boss fog
//      environmentalStart = Math.min(fog.environmentalStart, 10.0F);
//      environmentalEnd = Math.min(fog.environmentalEnd, 96.0F);