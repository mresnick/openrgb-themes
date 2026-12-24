// Indigo Tide: thick blue and purple waves rolling across each other,
// each from its own slowly wandering direction.
// For the OpenRGB Effects plugin's Shaders effect (GLSL 1.10, Shadertoy-style).

vec3 palette(float i)
{
    if (i < 0.5) return vec3(0.00, 0.49, 0.84);  // ocean blue
    if (i < 1.5) return vec3(0.71, 0.24, 1.00);  // orchid purple
    if (i < 2.5) return vec3(0.55, 0.00, 0.77);  // deep violet
    if (i < 3.5) return vec3(0.15, 0.25, 1.00);  // indigo blue
    return vec3(0.45, 0.10, 0.95);               // royal purple
}

// One wave: a broad soft crest travelling along a direction that drifts over time.
float wave(vec2 p, float t, float seed)
{
    float ang = seed * 2.39996 + 0.9 * sin(t * 0.045 + seed * 1.7)
                               + 0.5 * sin(t * 0.021 + seed * 4.1);
    vec2 dir = vec2(cos(ang), sin(ang));
    vec2 across = vec2(-dir.y, dir.x);
    float k = 3.2 + 1.2 * fract(seed * 0.618);       // about two thick crests across the case
    float speed = 0.45 + 0.35 * fract(seed * 0.382);
    // Bend each crest so it undulates along its length instead of running straight.
    float bend = 0.9 * sin(dot(p, across) * 2.6 + t * 0.30 + seed * 2.2)
               + 0.4 * sin(dot(p, across) * 5.3 - t * 0.23 + seed * 3.7);
    float s = 0.5 + 0.5 * sin(dot(p, dir) * k + bend - t * speed + seed * 5.3);
    return smoothstep(0.45, 0.85, s);                 // thick band, clear gap between crests
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 p = fragCoord.xy / iResolution.xy;
    p.x *= iResolution.x / iResolution.y;
    p -= vec2(0.5 * iResolution.x / iResolution.y, 0.5);
    float t = iTime;

    vec3 col = vec3(0.02, 0.01, 0.08);
    vec3 glow = vec3(0.0);

    for (int n = 0; n < 4; n++)
    {
        float i = float(n);
        float w = wave(p, t, i + 1.0);
        vec3 c = palette(i);
        float edge = w * (1.0 - w) * 4.0;          // bright rim along each crest's shoulders
        col = mix(col, c * 0.85, w * 0.9);       // later waves roll over earlier ones
        glow += c * (w + edge * 0.6);
    }
    col += glow * 0.08;

    fragColor = vec4(min(col, vec3(1.0)), 1.0);
}
