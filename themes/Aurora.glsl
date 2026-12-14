// Aurora: slow green and violet curtains drifting across the case.
// For the OpenRGB Effects plugin's Shaders effect (GLSL 1.10, Shadertoy-style).

float curtain(vec2 p, float t, float seed, float height)
{
    float y0 = height + 0.12 * sin(p.x * 2.3 + t * 0.21 + seed)
                      + 0.06 * sin(p.x * 5.1 - t * 0.17 + seed * 2.0);
    float d = p.y - y0;
    // Sharp lower edge, long soft fade upwards, like real aurora.
    float body = d > 0.0 ? exp(-d * 4.5) : exp(-d * d * 220.0);
    float rays = 0.55 + 0.45 * sin(p.x * 23.0 + sin(p.x * 3.0 + t * 0.4 + seed) * 4.0);
    return body * rays * (0.6 + 0.4 * sin(t * 0.13 + seed * 3.0));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 p = fragCoord.xy / iResolution.xy;
    p.x *= iResolution.x / iResolution.y;
    float t = iTime;

    vec3 col = mix(vec3(0.0, 0.03, 0.10), vec3(0.01, 0.0, 0.06), p.y);

    float a = curtain(p, t, 0.0, 0.30);
    float b = curtain(p + vec2(1.7, 0.0), t * 0.8, 2.1, 0.45);
    float c = curtain(p + vec2(4.2, 0.0), t * 1.1, 4.7, 0.20);

    vec3 green  = vec3(0.10, 1.00, 0.55);
    vec3 teal   = vec3(0.00, 0.75, 0.90);
    vec3 violet = vec3(0.55, 0.15, 1.00);

    // Each curtain turns from green at its base to violet higher up.
    col += a * mix(green, violet, clamp((p.y - 0.25) * 1.6, 0.0, 1.0));
    col += b * mix(teal, violet, clamp((p.y - 0.40) * 1.6, 0.0, 1.0)) * 0.8;
    col += c * mix(green, teal, p.y) * 0.7;

    fragColor = vec4(min(col, vec3(1.0)), 1.0);
}
