// Nebula: deep purple and blue gas clouds with twinkling stars.
// For the OpenRGB Effects plugin's Shaders effect (GLSL 1.10, Shadertoy-style).

float hash(vec2 p)
{
    // Sine-free hash: GPUs evaluate sin() of large numbers imprecisely, which shows as seams.
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p)
{
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 4; i++)
    {
        v += a * noise(p);
        p = p * 2.03 + vec2(1.7, 9.2);
        a *= 0.5;
    }
    return v;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 p = fragCoord.xy / iResolution.y;
    float t = iTime * 0.05;

    // Domain warping gives the gas its swirling look.
    vec2 w = vec2(fbm(p * 1.5 + vec2(t, 0.0)), fbm(p * 1.5 + vec2(5.2, 1.3 - t)));
    float n = fbm(p * 1.8 + 2.5 * w + vec2(-t * 0.5, t * 0.3));

    vec3 deep    = vec3(0.02, 0.0, 0.08);
    vec3 purple  = vec3(0.45, 0.05, 0.85);
    vec3 blue    = vec3(0.05, 0.35, 1.00);
    vec3 magenta = vec3(1.00, 0.20, 0.75);

    vec3 col = mix(deep, purple, smoothstep(0.25, 0.65, n));
    col = mix(col, blue, smoothstep(0.45, 0.85, w.x) * 0.8);
    col = mix(col, magenta, smoothstep(0.62, 0.80, n) * 0.6);

    // Stars: a few grid cells hold one, twinkling at its own pace.
    vec2 cell = floor(fragCoord.xy / 5.0);
    float h = hash(cell);
    if (h > 0.93)
    {
        vec2 c = (cell + 0.5) * 5.0;
        float d = length(fragCoord.xy - c);
        float tw = 0.5 + 0.5 * sin(iTime * (1.0 + 3.0 * hash(cell + 3.1)) + h * 40.0);
        col += vec3(0.9, 0.9, 1.0) * tw * smoothstep(2.2, 0.0, d);
    }

    fragColor = vec4(min(col, vec3(1.0)), 1.0);
}
