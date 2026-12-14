// Breathing palette: a calm gradient of a few chosen colours that gently
// breathes and slowly drifts. Change the colours below to taste.
// For the OpenRGB Effects plugin's Shaders effect (GLSL 1.10, Shadertoy-style).

vec3 paletteAt(float x)
{
    vec3 c0 = vec3(0.55, 0.20, 1.00);   // violet
    vec3 c1 = vec3(0.15, 0.35, 1.00);   // blue
    vec3 c2 = vec3(0.95, 0.30, 0.75);   // pink
    x = fract(x) * 3.0;
    if (x < 1.0) return mix(c0, c1, smoothstep(0.0, 1.0, x));
    if (x < 2.0) return mix(c1, c2, smoothstep(1.0, 2.0, x));
    return mix(c2, c0, smoothstep(2.0, 3.0, x));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 p = fragCoord.xy / iResolution.xy;
    float t = iTime;

    vec3 col = paletteAt(p.x * 0.6 + p.y * 0.25 + t * 0.02);
    float breath = 0.40 + 0.60 * (0.5 + 0.5 * sin(t * 6.2832 / 7.0));   // one breath every 7 s

    fragColor = vec4(col * breath, 1.0);
}
