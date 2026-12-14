// Matrix rain: green streaks falling down the case.
// For the OpenRGB Effects plugin's Shaders effect (GLSL 1.10, Shadertoy-style).

float hash(vec2 p)
{
    // Sine-free hash: GPUs evaluate sin() of large numbers imprecisely, which shows as seams.
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    float colW = 4.0;
    float rowH = 3.0;
    float cx = floor(fragCoord.x / colW);
    float h = hash(vec2(cx, 1.0));

    // Each column has its own speed and phase; the head falls from the top.
    float rows = iResolution.y / rowH;
    float speed = 6.0 + 10.0 * h;                 // rows a second
    float len = 8.0 + 14.0 * hash(vec2(cx, 2.0)); // trail length in rows
    float span = rows + len + 10.0 * hash(vec2(cx, 3.0));
    float head = rows - mod(iTime * speed + h * 97.0, span);
    float row = floor(fragCoord.y / rowH);
    float behind = row - head;                     // rows above the head

    float trail = (behind >= 0.0 && behind < len) ? 1.0 - behind / len : 0.0;

    // Glyph flicker: each cell changes brightness a few times a second.
    float glyph = 0.55 + 0.45 * hash(vec2(cx * 7.0 + row, floor(iTime * 4.0 + h * 9.0)));

    vec3 col = vec3(0.0, 0.05, 0.01);
    col += vec3(0.05, 0.85, 0.25) * trail * trail * glyph;
    // The leading glyph is nearly white.
    col += vec3(0.6, 1.0, 0.7) * smoothstep(1.5, 0.0, abs(behind)) * step(-0.5, behind);

    fragColor = vec4(min(col, vec3(1.0)), 1.0);
}
