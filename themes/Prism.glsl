// Prism: soft rainbow bands that slowly fold over one another.
// For the OpenRGB Effects plugin's Shaders effect (GLSL 1.10, Shadertoy-style).
// HSVToRGB is provided by the plugin.

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 p = fragCoord.xy / iResolution.y;
    float t = iTime * 0.15;

    float fold = sin(p.x * 1.3 + t) * 0.35 + sin(p.y * 2.1 - t * 1.3 + p.x * 0.7) * 0.25;
    float h = fract(p.x * 0.32 + p.y * 0.25 + fold * 0.6 + t * 0.2);
    float v = 0.80 + 0.20 * sin(p.x * 2.0 - p.y * 3.0 + t * 2.0);

    fragColor = vec4(HSVToRGB(vec3(h, 0.85, v)), 1.0);
}
