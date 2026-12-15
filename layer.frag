#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float clockTime;
    float gain;
    float mode;
    float opacityFactor;
    vec4 motion;
    vec3 rates;
    vec4 baseTint;
    vec4 firstTint;
    vec4 secondTint;
};
layout(binding = 1) uniform sampler2D tex0;
layout(binding = 2) uniform sampler2D tex1;
layout(binding = 3) uniform sampler2D tex2;
layout(binding = 4) uniform sampler2D tex3;

// Qt supplies premultiplied textures. Use two moving samples and fade
// at the wrap so the motion has no visible reset.
vec4 drift(sampler2D layer, vec2 p, vec2 velocity, float time) {
    float a = fract(time);
    float b = fract(time + 0.5);
    vec4 first = texture(layer, p - velocity * (a - 0.5));
    vec4 second = texture(layer, p - velocity * (b - 0.5));
    return mix(first, second, abs(2.0 * a - 1.0));
}

vec4 fabric(vec2 p) {
    float t = clockTime * motion.x;
    float ripple = p.x * 18.0 - 5.4 * t + sin(8.0 * p.y + t);
    vec2 weave = texture(tex1, fract(vec2(p.x - t * 0.48, p.y * 0.4))).rg * 2.0 - 1.0;
    float fold = sin(ripple) + 0.42 * sin(ripple * 1.9 + p.y * 4.0);
    vec2 warped = p + motion.y * (vec2(0.014, 0.031) * fold + weave * 0.012);
    vec3 mask = texture(tex0, warped).rgb;
    vec3 ink = mix(mix(baseTint.rgb, firstTint.rgb, mask.r), secondTint.rgb, mask.g);
    float grain = texture(tex2, fract(warped * vec2(6.0, 3.0))).r;
    float light = 1.05 + motion.y * (0.72 * cos(ripple) + weave.x * 0.7);
    return vec4((ink * mask.b + 0.018) * light * (0.58 + 0.84 * grain), 1.0);
}

vec4 over(vec4 front, vec4 back) {
    return front + (1.0 - front.a) * back;
}

void main() {
    vec2 p = qt_TexCoord0;
    vec4 pixel;
    if (mode < 0.5) {
        if (motion.z != 0.0) p.x = fract(p.x + clockTime * motion.z);
        pixel = texture(tex0, p);
    } else if (mode < 1.5) {
        pixel = fabric(p);
    } else if (mode < 2.5) {
        vec2 flow = texture(tex1, p).rg - 0.5;
        pixel = drift(tex0, p, flow * 0.15 * motion.y, clockTime * motion.x * 2.0);
    } else if (mode < 3.5) {
        vec2 weight = texture(tex1, p).rg;
        float wind = clockTime * motion.x * 6.2831853;
        vec2 sway = vec2(sin(wind + p.y * 4.0), cos(wind * 1.7 + p.x * 8.0));
        pixel = texture(tex0, p + weight * sway * motion.y * vec2(0.055, 0.024));
    } else {
        vec2 flow = (texture(tex0, p).rg - 0.5) * 0.28;
        vec3 time = rates * clockTime * 2.8;
        vec4 far = drift(tex1, p, flow, time.x);
        vec4 mid = drift(tex2, p, flow, time.y);
        vec4 near = drift(tex3, p, flow, time.z);
        pixel = over(near, over(mid, far));
    }
    fragColor = vec4(min(pixel.rgb * gain, vec3(pixel.a)), pixel.a) * qt_Opacity * opacityFactor;
}
