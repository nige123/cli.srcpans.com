# Copyright Nige Ltd. Author: Nigel Hamilton.
sub ($name) {
    my %types = qw(
        avif image/avif
        bmp image/bmp
        css text/css
        csv text/csv
        docx application/vnd.openxmlformats-officedocument.wordprocessingml.document
        epub application/epub+zip
        gif image/gif
        gz application/gzip
        htm text/html
        html text/html
        ico image/vnd.microsoft.icon
        ics text/calendar
        jpeg image/jpeg
        jpg image/jpeg
        js text/javascript
        json application/json
        jsonld application/ld+json
        m4a audio/mp4
        md text/markdown
        mjs text/javascript
        mp3 audio/mpeg
        mp4 video/mp4
        ogg audio/ogg
        otf font/otf
        pdf application/pdf
        png image/png
        pptx application/vnd.openxmlformats-officedocument.presentationml.presentation
        rtf application/rtf
        svg image/svg+xml
        tif image/tiff
        tiff image/tiff
        ttf font/ttf
        txt text/plain
        wasm application/wasm
        wav audio/wav
        webm video/webm
        webp image/webp
        woff font/woff
        woff2 font/woff2
        xlsx application/vnd.openxmlformats-officedocument.spreadsheetml.sheet
        xml application/xml
        yaml application/yaml
        yml application/yaml
        zip application/zip
    );
    my ($ending) = $name =~ m{[^/\\]\.([A-Za-z0-9]+)\z};
    return $types{ lc($ending // '') } // 'application/octet-stream';
};
