// Lava lamp: warm blobs rising, merging and sinking again.
// For the OpenRGB Effects plugin's Shaders effect (GLSL 1.10, Shadertoy-style).

float blob(vec2 p, float i, float t)
{
    float x = 0.5 + 0.38 * sin(i * 1.93 + t * 0.07 * (1.0 + 0.3 * sin(i)));
    float y = 0.5 + 0.62 * sin(t * (0.09 + 0.025 * i) + i * 2.7);
    float r = 0.17 + 0.05 * sin(i * 3.1);
    vec2 d = p - vec2(x * iResolution.x / iResolution.y, y);
    return r * r / dot(d, d);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 p = fragCoord.xy / iResolution.xy;
    float aspect = iResolution.x / iResolution.y;
    vec2 q = vec2(p.x * aspect, p.y);
    float t = iTime;

    float f = 0.0;
    for (int k = 0; k < 6; k++)
    {
        f += blob(q, float(k), t);
    }

    // Deep wine background, slightly lighter at the bottom where the lamp heats.
    vec3 col = mix(vec3(0.28, 0.0, 0.12), vec3(0.10, 0.0, 0.14), p.y);

    float edge = smoothstep(0.85, 1.15, f);
    float core = smoothstep(1.4, 3.0, f);
    vec3 wax  = mix(vec3(1.0, 0.18, 0.02), vec3(1.0, 0.55, 0.05), core);
    col = mix(col, wax, edge);

    fragColor = vec4(col, 1.0);
}
