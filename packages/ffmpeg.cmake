ExternalProject_Add(ffmpeg
    DEPENDS
        amf-headers
        nvcodec-headers
        bzip2
        gmp
        lame
        libass
        libpng
        libsoxr
        libbs2b
        libwebp
        libzimg
        libmysofa
        fontconfig
        harfbuzz
        opus
        speex
        vorbis
        libxml2
        libplacebo
        shaderc
        dav1d
        mbedtls
    GIT_REPOSITORY https://github.com/FFmpeg/FFmpeg.git
    SOURCE_DIR ${SOURCE_LOCATION}
    GIT_TAG 705286a8a7a8f9118465b2bd83f99a6f066dcbbc  # win-v4: FFmpeg master 705286a (upstream tarifin yamalari master icin)
    UPDATE_COMMAND ""
    CONFIGURE_COMMAND ${EXEC} CONF=1 <SOURCE_DIR>/configure
        --cross-prefix=${TARGET_ARCH}-
        --prefix=${MINGW_INSTALL_PREFIX}
        --arch=${TARGET_CPU}
        --target-os=mingw32
        --target-exec=wine
        --pkg-config-flags=--static
        --enable-cross-compile

        --disable-gpl
        --disable-nonfree
        --enable-version3
        --enable-static
        --disable-shared
        --disable-vulkan
        --disable-iconv
        --enable-stripping

        --disable-muxers
        --disable-decoders
        --disable-encoders
        --disable-demuxers
        --disable-parsers
        --disable-protocols
        --disable-filters
        --disable-doc
        # --disable-postproc: FFmpeg master libpostproc'u kaldirdi (2026-09-10, run 34419953653)
        --disable-programs
        --disable-gray
        --disable-swscale-alpha

        --enable-bsfs

        --enable-amf
        --enable-cuda
        --enable-nvdec
        --enable-nvenc
        --enable-cuvid
        --enable-dxva2
        --enable-libmfx
        --enable-d3d11va
        --enable-ffnvcodec

        --disable-vaapi
        --disable-vdpau
        --disable-bzlib
        --disable-libmfx
        --disable-libuavs3d
        --disable-linux-perf
        --disable-videotoolbox
        --disable-audiotoolbox

        --enable-small
        --enable-hwaccels
        --enable-optimizations
        --enable-runtime-cpudetect

        --enable-mbedtls

        --disable-libjxl
        --enable-libdav1d
        --enable-libplacebo
        # libvpl (Intel QSV) cikarildi: clang 22 ile derlenmiyor, Nightmare d3d11va kullanir (2026-09-10)
        --enable-libbs2b
        --enable-libwebp
        --enable-libzimg
        --enable-libxml2
        --enable-libsoxr
        --enable-libspeex
        --enable-libmysofa
        # --enable-libshaderc: master configure'da yok, cikarildi (2026-09-10)
        --enable-libfribidi
        --enable-libfreetype

        --enable-avutil
        --enable-avcodec
        --enable-avfilter
        --enable-avformat
        --enable-avdevice
        --enable-swscale
        --enable-swresample

        --enable-decoder=flv
        --enable-decoder=h263
        --enable-decoder=h263i
        --enable-decoder=h263p
        --enable-decoder=h264*
        --enable-decoder=mpeg1video
        --enable-decoder=mpeg2*
        --enable-decoder=mpeg4*
        --enable-decoder=vp6
        --enable-decoder=vp6a
        --enable-decoder=vp6f
        --enable-decoder=vp8*
        --enable-decoder=vp9*
        --enable-decoder=hevc*
        --enable-decoder=av1*
        --enable-decoder=libdav1d
        --enable-decoder=theora
        --enable-decoder=msmpeg*
        --enable-decoder=mjpeg*
        --enable-decoder=wmv*

        --enable-decoder=aac*
        --enable-decoder=ac3
        --enable-decoder=alac
        --enable-decoder=als
        --enable-decoder=ape
        --enable-decoder=atrac*
        --enable-decoder=eac3
        --enable-decoder=flac
        --enable-decoder=gsm*
        --enable-decoder=mp1*
        --enable-decoder=mp2*
        --enable-decoder=mp3*
        --enable-decoder=mpc*
        --enable-decoder=opus
        --enable-decoder=ra*
        --enable-decoder=ralf
        --enable-decoder=shorten
        --enable-decoder=tak
        --enable-decoder=tta
        --enable-decoder=vorbis
        --enable-decoder=wavpack
        --enable-decoder=wma*
        --enable-decoder=pcm*
        --enable-decoder=dsd*
        --enable-decoder=dca
        # win-v9 (2026-12-29): kendi arsivindeki dosyalar. TrueHD/MLP olmadan
        # Blu-ray kaynakli filmler SESSIZ oynuyordu (demuxer vardi, cozucu yoktu).
        # Android motoruyla ayni liste. Hepsi FFmpeg'in kendi kodu, LGPL.
        --enable-decoder=truehd
        --enable-decoder=mlp
        --enable-decoder=adpcm_ms
        --enable-decoder=adpcm_ima_wav
        --enable-decoder=adpcm_ima_qt
        --enable-decoder=amrnb
        --enable-decoder=amrwb
        --enable-decoder=dvvideo
        --enable-decoder=vc1

        --enable-decoder=ssa
        --enable-decoder=ass
        --enable-decoder=dvbsub
        --enable-decoder=dvdsub
        # pgssub: Blu-ray resim altyazisi (hdmv_pgs_subtitle), Nightmare TV 2.3.7.
        --enable-decoder=pgssub
        --enable-decoder=srt
        --enable-decoder=stl
        --enable-decoder=subrip
        --enable-decoder=subviewer
        --enable-decoder=subviewer1
        --enable-decoder=text
        --enable-decoder=vplayer
        --enable-decoder=webvtt
        --enable-decoder=movtext
        # MOTOR PAKETI (2026-10-29): EIA-608/708 kapali altyazi. Configure adi
        # ccaption (codec adi cc_dec; "--enable-decoder=cc_dec" hicbir seyle
        # eslesmez, configure yalniz uyarir). mpv sub-cc izi bunu ister. LGPL.
        --enable-decoder=ccaption

        --enable-decoder=mjpeg
        --enable-decoder=ljpeg
        --enable-decoder=jpegls
        --enable-decoder=jpeg2000
        --enable-decoder=png
        --enable-decoder=gif
        --enable-decoder=bmp
        --enable-decoder=tiff
        --enable-decoder=webp
        --enable-decoder=jpegls

        --enable-demuxer=concat
        --enable-demuxer=data
        --enable-demuxer=flv
        --enable-demuxer=hls
        --enable-demuxer=latm
        --enable-demuxer=live_flv
        --enable-demuxer=loas
        --enable-demuxer=m4v
        --enable-demuxer=mov
        --enable-demuxer=mpegps
        --enable-demuxer=mpegts
        --enable-demuxer=mpegvideo
        --enable-demuxer=hevc
        --enable-demuxer=rtsp
        --enable-demuxer=mpeg4
        --enable-demuxer=mjpeg*
        --enable-demuxer=avi
        --enable-demuxer=av1
        --enable-demuxer=matroska
        --enable-demuxer=dash
        --enable-demuxer=webm_dash_manifest

        --enable-demuxer=aac
        --enable-demuxer=ac3
        --enable-demuxer=aiff
        --enable-demuxer=ape
        --enable-demuxer=asf
        --enable-demuxer=au
        --enable-demuxer=avi
        --enable-demuxer=flac
        --enable-demuxer=flv
        --enable-demuxer=matroska
        --enable-demuxer=mov
        --enable-demuxer=m4v
        --enable-demuxer=mp3
        --enable-demuxer=mpc*
        --enable-demuxer=ogg
        --enable-demuxer=pcm*
        --enable-demuxer=rm
        --enable-demuxer=shorten
        --enable-demuxer=tak
        --enable-demuxer=tta
        --enable-demuxer=wav
        --enable-demuxer=wv
        --enable-demuxer=xwma
        --enable-demuxer=dsf
        --enable-demuxer=truehd
        --enable-demuxer=dv
        --enable-demuxer=dts
        --enable-demuxer=dtshd

        --enable-demuxer=ass
        --enable-demuxer=srt
        --enable-demuxer=stl
        --enable-demuxer=webvtt
        --enable-demuxer=subviewer
        --enable-demuxer=subviewer1
        --enable-demuxer=vplayer

        --enable-parser=h263
        --enable-parser=h264
        --enable-parser=hevc
        --enable-parser=mpeg4
        --enable-parser=mpeg4video
        --enable-parser=mpegvideo

        --enable-parser=aac*
        --enable-parser=ac3
        --enable-parser=cook
        --enable-parser=flac
        --enable-parser=gsm
        --enable-parser=mpegaudio
        --enable-parser=tak
        --enable-parser=vorbis
        --enable-parser=dca
        --enable-parser=mlp
        --enable-parser=vc1

        --enable-filter=overlay
        --enable-filter=equalizer
        # --- Nightmare TV eklemeleri (2026-08-22) ---
        # Ayristirici: TR canli kanallari 1080i25 geliyor ve stok derlemede
        # HICBIR ayristirici yok, mpv "Creating filter 'yadif' failed" deyip
        # ham taramali kareyi basiyordu. Olculdu: tam libmpv ile cikis
        # 25 -> 50 fps, tarak disi kayboldu.
        # Ikisi de LGPL 2.1+, yani --disable-gpl / -Dgpl=false duruşu bozulmaz.
        --enable-filter=yadif
        --enable-filter=bwdif
        # idet (2026-10-10, Nightmare TV): bu saglayicida 1080/25 kanallarin cogu
        # aslinda ilerlemeli ya da PsF (kayitlarda olculdu: Show TV 4K 400/400,
        # ATV 4K 395/400 ilerlemeli); ayristirici hepsini ikiye bolup netligi
        # dusuruyor ve pirildatiyor. idet her kareyi olcup taramali bayragini ve
        # alan sirasini KARENIN USTUNE yaziyor; arkasindaki bwdif deint=interlaced
        # yalniz gercekten taramali kareleri ayristiriyor. LGPL 2.1+.
        --enable-filter=idet
        # ALTYAPI FILTRELERI — BUNLAR OLMADAN YUKARIDAKI IKISI CALISMAZ.
        #
        # 2026-08-23te olculdu, 2026-09-21de AYNI ARIZA GERI GELDI.
        # yadif/bwdif tek basina YETMIYOR: lavfi grafigi kurulurken bicim
        # donusumu icin scale/format gerekiyor. Yoklugunda mpv soyle der:
        #   ffmpeg: 'scale' filter not present, cannot convert formats.
        #   ffmpeg: src: nv12   (dxva2 donanim cozumunun cikisi)
        #   lavfi: failed to configure the filter graph
        #   vf: Disabling filter bwdif.00 because it has failed.
        # Yani ayar duruyor, filtre ikilide GORUNUYOR, grafik hic kurulmuyor.
        # Belirti: kayan yazida yatay ikizlenme (tarak), vfps=25 sabit.
        #
        # KURAL: ikilide filtre adinin gecmesi kanit degildir. Yeni bir
        # win-vN dali acilirken bu blok TASINMAK ZORUNDA; win-v4 upstreamden
        # sifirdan dallandi, blok tasinmadi ve ariza aynen geri geldi.
        --enable-filter=scale
        --enable-filter=format
        --enable-filter=null
        --enable-filter=copy
        --enable-filter=setpts
        --enable-filter=aformat
        --enable-filter=aresample
        --enable-filter=anull
        --enable-filter=asetpts
        # GORUNTU FILTRELERI: dusuk bit hizli IPTVde gurultu ve bantlanma
        # var. atadenoise = uyarlamali zamansal denoise (ucuz, detay korur),
        # unsharp = keskinlestirme, gradfun = bantlanma.
        # hqdn3d BILEREK YOK: ffmpegde GPL, bizim derleme --disable-gpl;
        # beyaz listeye yazmak sessizce etkisiz kalir.
        # nlmeans BILEREK YOK: kalitesi iyi ama 1080p50 canlida yetismez.
        --enable-filter=atadenoise
        --enable-filter=unsharp
        --enable-filter=gradfun
        # TEKRAR KARE AYIKLAMA (2026-10-10, Nightmare TV): 50 fps kapta 25 fps
        # goruntu tasiyan yayinlarda tekrar kare sikistirma gurultusuyle farkli
        # geliyor ve doku saniyede 25 kez kipirdiyor (sahip olcumu, dag ve yuz).
        # select: sahne farki esigiyle tekrar kareyi atar (scene_sad'i configure
        # kendisi secer). decimate: her N karede en benzerini atar (cycle=2).
        # Ikisi de LGPL 2.1+. mpdecimate BILEREK YOK: configure'da
        # mpdecimate_filter_deps="gpl", bizim derleme --disable-gpl.
        --enable-filter=select
        --enable-filter=decimate
        # fps: decimate girisin sabit kare hizini ister; kap bildirmeyince (MKV) mpv
        # bilinmeyen hiz verir ve decimate "Failed to configure output pad" ile
        # kurulamaz (2026-10-10 olculdu). fps=50,decimate=cycle=2 boyle calisir. LGPL.
        --enable-filter=fps
        # LGPL KARSILIKLAR (2026-10-10): GPL filtrelerin yerine, uygulamada
        # kendiliginden acilmaz; olculup ayara baglanir.
        #  deblock    : blok azaltma (pp/spp/fspp/uspp/pp7 GPL)
        #  estdif     : kenar yonlu ayristirici (nnedi/kerndeint/mcdeint GPL)
        #  fieldmatch : ters telesine, decimate ile (pullup GPL)
        #  fftdnoiz   : FFT gurultu azaltma (hqdn3d/owdenoise/vaguedenoiser GPL)
        --enable-filter=deblock
        --enable-filter=estdif
        --enable-filter=fieldmatch
        --enable-filter=fftdnoiz
        # SES FILTRELERI: iki ayar bunlar olmadan olu kaliyor.
        #  - "Akilli ses > Gece" af=lavfi=[dynaudnorm=...] yaziyor,
        #    mpv "No such filter: 'dynaudnorm'" deyip grafigi kuramiyor.
        #  - "Kanal Sesi Dengeleyici" af=loudnorm=... yaziyor,
        #    mpv "Option af: loudnorm doesn't exist" ile reddediyor.
        # Ikisi de LGPL 2.1+ (af_dynaudnorm.c / af_loudnorm.c kontrol edildi).
        --enable-filter=dynaudnorm
        --enable-filter=loudnorm
        # MOTOR PAKETI (2026-10-29, sahip onayi): olcum ve ses filtreleri.
        #  astats         : ses istatistigi (kayitta otomatik an, yer imi)
        #  ebur128        : LUFS olcumu (Ses Hafizasi)
        #  silencedetect  : sessizlik sinirlari (altyazi hizalama, sessiz yayin)
        #  freezedetect   : donuk kare bekcisi (scene_sad'i configure secer)
        #  dialoguenhance : stereodan konusma merkezi
        #  speechnorm     : konusma seviyeleme
        #  bbox           : siyah kenar olcumu. cropdetect BILEREK YOK:
        #                   configure'da cropdetect_filter_deps="gpl",
        #                   bizim derleme --disable-gpl; bbox LGPL karsiligi.
        # Hepsi LGPL 2.1+ (kaynak basliklari 705286a'da kontrol edildi).
        --enable-filter=astats
        --enable-filter=ebur128
        --enable-filter=silencedetect
        --enable-filter=freezedetect
        --enable-filter=dialoguenhance
        --enable-filter=speechnorm
        --enable-filter=bbox
        # Muxer: stok derleme --disable-muxers ve tek bir --enable-muxer= yok.
        # spdif olmadan `audio-spdif` (Ses Passthrough) ses aygitini HIC
        # acmiyor ve oynatma sessizce donuyor. mpegts/matroska olmadan
        # `stream-record` "Output format not found" deyip dosya uretmiyor.
        --enable-muxer=spdif
        --enable-muxer=mpegts
        --enable-muxer=matroska

        --enable-protocol=async
        --enable-protocol=cache
        --enable-protocol=crypto
        --enable-protocol=data
        --enable-protocol=ffrtmphttp
        --enable-protocol=file
        --enable-protocol=ftp
        --enable-protocol=hls
        --enable-protocol=http
        --enable-protocol=httpproxy
        --enable-protocol=https
        --enable-protocol=pipe
        --enable-protocol=rtmp
        --enable-protocol=rtmps
        --enable-protocol=rtmpt
        --enable-protocol=rtmpts
        --enable-protocol=rtp
        --enable-protocol=subfile
        --enable-protocol=tcp
        --enable-protocol=tls
        --enable-protocol=srt

        --enable-encoder=mjpeg
        --enable-encoder=ljpeg
        --enable-encoder=jpegls
        --enable-encoder=jpeg2000
        --enable-encoder=png
        --enable-encoder=jpegls

        --enable-network

        ${ffmpeg_lto}
        --extra-cflags='-Wno-error=int-conversion'
        "--extra-libs='${ffmpeg_extra_libs}'" # -lstdc++ / -lc++ needs by libjxl and shaderc
    BUILD_COMMAND ${MAKE}
    INSTALL_COMMAND ${MAKE} install
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

force_rebuild_git(ffmpeg)
cleanup(ffmpeg install)
