# RPT Advanced DSP

Each directory under `components/` is an independently versioned library or adapter. Its Debian changelog, package names, ABI and build instructions are in that directory.

| Component | Purpose |
| --- | --- |
| librptadvctcss | Continuous Tone-Coded Squelch System |
| librptadvdcs | Digital-Coded Squelch |
| librptadvdtmf | Dual-tone multi-frequency signaling |
| librptadvsquelch | Squelch processing |
| rptadv-ffmpeg-adapter | FFmpeg integration |
| rptadv-samplerate-adapter | Sample-rate conversion |
| rptadv-rnnoise-adapter | RNNoise noise suppression |

Pull requests run the affected components’ quality, packaging and native installation checks on Debian 13 AMD64 and ARM64, including each component’s required AMD64 coverage. Changes to shared tooling select all components. Each job checks out the exact component tree so its source archive contains just that component.

Releases are published here with component-specific tags such as `rptadv-ffmpeg-adapter/v0.1.0-alpha.4`. Each release contains the qualified packages for that component.
