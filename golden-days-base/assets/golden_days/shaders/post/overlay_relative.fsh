#version 330
#extension GL_ARB_separate_shader_objects : require

uniform sampler2D InSampler;
uniform sampler2D OverlaySampler;

#ifdef VULKAN
layout(location = 0) in vec2 texCoord;
#else
in vec2 texCoord;
#endif

layout(std140) uniform SamplerInfo {
    vec2 InSize;
    vec2 OutSize;
};

layout(std140) uniform OverlayConfig {
    vec2 OverlaySize;
    // The position on the screen, [0,1]
    vec2 OverlayPosition;
    // The point of the image to use as the center pivot point, [0,1]
    vec2 OverlayPivot;
    int OverlayScale;
};

#ifdef VULKAN
layout(location = 0) out vec4 fragColor;
#else
out vec4 fragColor;
#endif

void main() {
    vec4 color = texture(InSampler, texCoord);
    vec2 correctedTexCoord = vec2(texCoord.x, 1.0 - texCoord.y);
    vec2 screenCoord = InSize * correctedTexCoord;

    vec2 anchoredPosition = InSize * OverlayPosition;
    anchoredPosition.x = anchoredPosition.x - OverlaySize.x * OverlayPivot.x;
    anchoredPosition.y = anchoredPosition.y - OverlaySize.y * OverlayPivot.y;
    vec4 overlay = vec4(0.0);
    vec2 scaledOverlaySize = OverlaySize * OverlayScale;
    if(all(greaterThan(screenCoord, anchoredPosition)) && all(lessThan(screenCoord, anchoredPosition + scaledOverlaySize))) {
        overlay = texture(OverlaySampler, (screenCoord - anchoredPosition) / scaledOverlaySize);
    }

    fragColor = vec4(mix(color.rgb, overlay.rgb, overlay.a), 1.0);
}
