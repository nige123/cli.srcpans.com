// Copyright Nige Ltd. Author: Nigel Hamilton.
function run(text) {
    const field = /(?:"((?:[^"]|"")*)"|([^",\r\n]*))(,|\r\n|\n|\r|$)/y;
    const records = [];
    while (field.lastIndex < text.length) {
        const record = [];
        let end;
        do {
            const read = field.exec(text);
            if (!read) throw new Error("INVALID_CSV: a quoted field is not closed, or a quote is out of place");
            record.push(read[1] === undefined ? read[2] : read[1].replaceAll('""', '"'));
            end = read[3];
        } while (end === ",");
        records.push(record);
    }
    return records;
}
