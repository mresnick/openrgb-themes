// Ember: smouldering reds with sparks drifting upwards.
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
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
               mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 p = fragCoord.xy / iResolution.y;
    float y = fragCoord.y / iResolution.y;
    float t = iTime;

    // Glowing bed of coals that breathes slowly, hottest at the bottom.
    float n = noise(p * 3.0 + vec2(0.0, -t * 0.25)) * 0.6 + noise(p * 7.0 + vec2(t * 0.1, -t * 0.6)) * 0.4;
    float heat = clamp(n * 1.3 - y * 0.9 + 0.15 * sin(t * 0.7), 0.0, 1.0);
    vec3 col = mix(vec3(0.12, 0.0, 0.0), vec3(0.85, 0.08, 0.0), heat);
    col = mix(col, vec3(1.0, 0.45, 0.0), smoothstep(0.65, 1.0, heat));

    // Sparks: one per column cell, rising and swaying, fading as they climb.
    float cellW = 7.0;
    float cx = floor(fragCoord.x / cellW);
    float h = hash(vec2(cx, 7.0));
    float speed = 0.08 + 0.12 * h;
    float sy = fract(t * speed + h * 13.0);
    float sx = (cx + 0.5 + 1.8 * sin(t * (0.8 + h) + h * 20.0)) * cellW;
    vec2 sp = vec2(sx, sy * iResolution.y * 1.2 - 0.1 * iResolution.y);
    float d = length(fragCoord.xy - sp);
    float spark = smoothstep(3.2, 0.0, d) * (1.0 - sy * sy) * step(0.3, h);
    col += vec3(1.0, 0.75, 0.25) * spark * 1.4;

    fragColor = vec4(min(col, vec3(1.0)), 1.0);
}
