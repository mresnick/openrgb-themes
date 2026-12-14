// Offscreen renderer for OpenRGB Effects-plugin shaders (Shadertoy-style mainImage).
// usage: preview <shader.glsl> <out-dir> <seconds> <fps> [width height scale]
// Writes out-dir/f-0000.png... (each pixel enlarged scale times; default 176 x 69, x4) and
// prints the average colour. Exits 2 with the compiler message if the shader does not compile.
use std::borrow::Cow;

const VS: &str = r#"
@vertex fn vs_main(@builtin(vertex_index) i: u32) -> @builtin(position) vec4<f32> {
    var p = array<vec2<f32>, 3>(vec2(-1.0, -1.0), vec2(3.0, -1.0), vec2(-1.0, 3.0));
    return vec4(p[i], 0.0, 1.0);
}"#;

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let src = std::fs::read_to_string(&a[1]).expect("shader");
    let out = std::path::PathBuf::from(&a[2]);
    let secs: f32 = a[3].parse().unwrap();
    let fps: f32 = a[4].parse().unwrap();
    let (w, h, scale): (u32, u32, u32) = if a.len() > 7 { (a[5].parse().unwrap(), a[6].parse().unwrap(), a[7].parse().unwrap()) } else { (176, 69, 4) };
    std::fs::create_dir_all(&out).unwrap();

    let glsl = format!(
        "#version 450\nlayout(location=0) out vec4 outColor;\n\
         layout(set=0,binding=0) uniform U {{ vec4 res; vec4 tm; }} u;\n\
         #define iResolution (u.res.xyz)\n#define iTime (u.tm.x)\n\
         vec3 HSVToRGB(vec3 c){{return mix(vec3(1.),clamp((abs(fract(c.x+vec3(3,2,1)/3.)*6.-3.)-1.),0.,1.),c.y)*c.z;}}\n\
         {src}\n\
         void main(){{ vec4 color=vec4(0.0,0.0,0.0,1.0); mainImage(color, vec2(gl_FragCoord.x, u.res.y-gl_FragCoord.y)); outColor=vec4(color.xyz,1.0); }}\n");

    pollster::block_on(async {
        let inst = wgpu::Instance::new(&wgpu::InstanceDescriptor::default());
        let adapter = inst.request_adapter(&wgpu::RequestAdapterOptions::default()).await.expect("adapter");
        let (dev, q) = adapter.request_device(&wgpu::DeviceDescriptor::default(), None).await.expect("device");
        dev.push_error_scope(wgpu::ErrorFilter::Validation);
        let fsm = dev.create_shader_module(wgpu::ShaderModuleDescriptor {
            label: None,
            source: wgpu::ShaderSource::Glsl { shader: Cow::Owned(glsl), stage: wgpu::naga::ShaderStage::Fragment, defines: Default::default() },
        });
        if let Some(e) = dev.pop_error_scope().await { eprintln!("SHADER ERROR: {e}"); std::process::exit(2); }
        let vsm = dev.create_shader_module(wgpu::ShaderModuleDescriptor { label: None, source: wgpu::ShaderSource::Wgsl(Cow::Borrowed(VS)) });
        let ubuf = dev.create_buffer(&wgpu::BufferDescriptor { label: None, size: 32, usage: wgpu::BufferUsages::UNIFORM | wgpu::BufferUsages::COPY_DST, mapped_at_creation: false });
        let bgl = dev.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor { label: None, entries: &[wgpu::BindGroupLayoutEntry {
            binding: 0, visibility: wgpu::ShaderStages::FRAGMENT,
            ty: wgpu::BindingType::Buffer { ty: wgpu::BufferBindingType::Uniform, has_dynamic_offset: false, min_binding_size: None }, count: None }] });
        let bg = dev.create_bind_group(&wgpu::BindGroupDescriptor { label: None, layout: &bgl, entries: &[wgpu::BindGroupEntry { binding: 0, resource: ubuf.as_entire_binding() }] });
        let pl = dev.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor { label: None, bind_group_layouts: &[&bgl], push_constant_ranges: &[] });
        let fmt = wgpu::TextureFormat::Rgba8Unorm;
        dev.push_error_scope(wgpu::ErrorFilter::Validation);
        let pipe = dev.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: None, layout: Some(&pl),
            vertex: wgpu::VertexState { module: &vsm, entry_point: Some("vs_main"), compilation_options: Default::default(), buffers: &[] },
            primitive: Default::default(), depth_stencil: None, multisample: Default::default(),
            fragment: Some(wgpu::FragmentState { module: &fsm, entry_point: Some("main"), compilation_options: Default::default(),
                targets: &[Some(wgpu::ColorTargetState { format: fmt, blend: None, write_mask: wgpu::ColorWrites::ALL })] }),
            multiview: None, cache: None,
        });
        if let Some(e) = dev.pop_error_scope().await { eprintln!("PIPELINE ERROR: {e}"); std::process::exit(2); }
        let tex = dev.create_texture(&wgpu::TextureDescriptor { label: None, size: wgpu::Extent3d { width: w, height: h, depth_or_array_layers: 1 },
            mip_level_count: 1, sample_count: 1, dimension: wgpu::TextureDimension::D2, format: fmt,
            usage: wgpu::TextureUsages::RENDER_ATTACHMENT | wgpu::TextureUsages::COPY_SRC, view_formats: &[] });
        let view = tex.create_view(&Default::default());
        let bpr = (w * 4 + 255) / 256 * 256;
        let rb = dev.create_buffer(&wgpu::BufferDescriptor { label: None, size: (bpr * h) as u64, usage: wgpu::BufferUsages::MAP_READ | wgpu::BufferUsages::COPY_DST, mapped_at_creation: false });

        let n = (secs * fps).round() as u32;
        let mut sum = [0f64; 3];
        for f in 0..n {
            let t = f as f32 / fps;
            let u: [f32; 8] = [w as f32, h as f32, 1.0, 0.0, t, 0.0, 0.0, 0.0];
            q.write_buffer(&ubuf, 0, bytemuck::cast_slice(&u));
            let mut enc = dev.create_command_encoder(&Default::default());
            {
                let mut rp = enc.begin_render_pass(&wgpu::RenderPassDescriptor { label: None,
                    color_attachments: &[Some(wgpu::RenderPassColorAttachment { view: &view, resolve_target: None,
                        ops: wgpu::Operations { load: wgpu::LoadOp::Clear(wgpu::Color::BLACK), store: wgpu::StoreOp::Store } })],
                    depth_stencil_attachment: None, timestamp_writes: None, occlusion_query_set: None });
                rp.set_pipeline(&pipe); rp.set_bind_group(0, &bg, &[]); rp.draw(0..3, 0..1);
            }
            enc.copy_texture_to_buffer(
                wgpu::TexelCopyTextureInfo { texture: &tex, mip_level: 0, origin: wgpu::Origin3d::ZERO, aspect: wgpu::TextureAspect::All },
                wgpu::TexelCopyBufferInfo { buffer: &rb, layout: wgpu::TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(bpr), rows_per_image: Some(h) } },
                wgpu::Extent3d { width: w, height: h, depth_or_array_layers: 1 });
            q.submit([enc.finish()]);
            let slice = rb.slice(..);
            slice.map_async(wgpu::MapMode::Read, |_| {});
            dev.poll(wgpu::Maintain::Wait);
            let data = slice.get_mapped_range();
            let (sw, sh) = (w * scale, h * scale);
            let mut img = vec![0u8; (sw * sh * 3) as usize];
            for y in 0..sh { for x in 0..sw {
                let s = ((y / scale) * bpr + (x / scale) * 4) as usize;
                let d = ((y * sw + x) * 3) as usize;
                img[d..d + 3].copy_from_slice(&data[s..s + 3]);
            }}
            for y in 0..h { for x in 0..w { let s = (y * bpr + x * 4) as usize; for c in 0..3 { sum[c] += data[s + c] as f64; } } }
            drop(data); rb.unmap();
            let file = std::fs::File::create(out.join(format!("f-{f:04}.png"))).unwrap();
            let mut e = png::Encoder::new(std::io::BufWriter::new(file), sw, sh);
            e.set_color(png::ColorType::Rgb); e.set_depth(png::BitDepth::Eight);
            e.write_header().unwrap().write_image_data(&img).unwrap();
        }
        let px = (n * w * h) as f64;
        println!("{} frames; average colour {:.0} {:.0} {:.0}", n, sum[0] / px, sum[1] / px, sum[2] / px);
    });
}
