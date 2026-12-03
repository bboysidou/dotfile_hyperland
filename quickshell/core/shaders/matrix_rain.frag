#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 base;
    vec4 c0;
    vec4 c1;
    vec4 c2;
    vec4 c3;
    vec4 c4;
    vec4 c5;
    vec2 resolution;
    float time;
    float cell;
    float speedScale;
    float trailScale;
    float density;
    float changeRate;
    float glyphLow;
    float glyphCount;
};

layout(binding = 1) uniform sampler2D glyphs;

const vec2 ATLAS = vec2(16.0, 48.0);
const float EDGE = 0.02;

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

vec3 palette(float pick) {
    int i = int(floor(pick * 6.0));
    if (i == 0) return c0.rgb;
    if (i == 1) return c1.rgb;
    if (i == 2) return c2.rgb;
    if (i == 3) return c3.rgb;
    if (i == 4) return c4.rgb;
    return c5.rgb;
}

void main() {
    vec2 px = qt_TexCoord0 * resolution;
    vec2 id = floor(px / cell);
    vec2 local = fract(px / cell);
    float rows = ceil(resolution.y / cell);

    float seed = hash(vec2(id.x, 1.0));
    float len = (8.0 + hash(vec2(id.x, 2.0)) * 14.0) * trailScale;
    float speed = (3.6 + seed * 7.2) * speedScale;
    float head = mod(time * speed + seed * 97.0, rows + len);
    float behind = head - id.y;

    float trail = (behind >= 0.0 && behind < len) ? pow(1.0 - behind / len, 1.6) : 0.0;
    float lead = (behind >= 0.0 && behind < 1.0) ? 1.0 : 0.0;

    float tick = floor(time * changeRate + hash(id) * 10.0);
    float index = glyphLow + floor(hash(id + tick * 7.1) * glyphCount);
    vec2 slot = vec2(mod(index, ATLAS.x), floor(index / ATLAS.x));
    vec2 uv = (slot + clamp(local, EDGE, 1.0 - EDGE)) / ATLAS;
    float ink = texture(glyphs, uv).a;

    vec3 hue = palette(hash(vec2(id.x, 3.0)));
    vec3 colour = mix(hue, vec3(1.0), lead * 0.85);
    float lit = hash(vec2(id.x, 4.0)) < density ? 1.0 : 0.0;
    float level = trail * ink * lit;
    fragColor = vec4(mix(base.rgb, colour, level), 1.0) * qt_Opacity;
}
