# Built-in Encodings and Structured Serialization

`up` includes built-in standard library modules for common text encodings, binary wire formats, configuration formats, tabular data, and spreadsheets. Every structured parser returns a native `Json` value tree, so fields, arrays, and nested objects share one uniform API across formats.

All runtime code in `runtime/serde_codec.ll` is pruned automatically when unused and adds zero bytes to binaries that do not import these modules.

## Modules Overview

| Module | Format | Functions |
| --- | --- | --- |
| `encoding` | Base64, Base64URL, Base32, Base58, Hex, URL/Query, HTML entities, UTF-8/UTF-16LE/Latin-1, Varint, ZigZag | `base64Encode`, `base64Decode`, `base64UrlEncode`, `base64UrlDecode`, `base32Encode`, `base32Decode`, `base58Encode`, `base58Decode`, `hexEncode`, `hexDecode`, `urlEncode`, `urlDecode`, `queryParse`, `queryStringify`, `htmlEscape`, `htmlUnescape`, `utf8Valid`, `utf8Len`, `utf16LeEncode`, `utf16LeDecode`, `latin1Encode`, `latin1Decode`, `varintEncode`, `varintDecode`, `zigzagEncode`, `zigzagDecode` |
| `json` | RFC 8259 JSON | `parse`, `stringify`, `object`, `array` |
| `jsonl` | NDJSON / JSON Lines | `parse`, `stringify`, `count` |
| `csv` | RFC 4180 CSV and TSV | `parse`, `parseRecords`, `parseTyped`, `stringify`, `parseTsv`, `stringifyTsv` |
| `toml` | TOML v1.0 | `parse`, `stringify` |
| `yaml` | YAML 1.2 | `parse`, `stringify` |
| `xlsx` | OOXML `.xlsx` spreadsheets | `read`, `readSheet`, `sheetNames`, `write`, `writeSheet` |
| `ini` | INI and `.env` sections | `parse`, `stringify` |
| `xml` | Lightweight XML DOM | `parse`, `stringify` |
| `msgpack` | Binary MessagePack | `encode`, `decode` |
| `cbor` | RFC 8949 CBOR | `encode`, `decode` |

## Examples

### Text and Binary Encodings

```up
import encoding
import bytes

func main() {
    token = encoding.base64UrlEncode("user:42")
    assert(encoding.base64UrlDecode(token) == "user:42")

    b32 = encoding.base32Encode("foobar")
    assert(encoding.base32Decode(b32) == "foobar")

    q = encoding.queryParse("?page=2&sort=desc")
    assert(q["sort"].asStr() == "desc")

    encoded = encoding.varintEncode(encoding.zigzagEncode(-120))
    assert(encoding.zigzagDecode(encoding.varintDecode(encoded)) == -120)
}
```

### CSV, JSONL, and XLSX Spreadsheets

```up
import csv
import jsonl
import xlsx
import file

func main() {
    # Parse typed records from CSV
    rows = csv.parseTyped("city,temp,rain\nSeoul,22.5,false\nTokyo,24.0,true\n")
    assert(rows[0]["city"].asStr() == "Seoul")
    assert(rows[1]["rain"].asBool() == true)

    # Write and read JSONL
    ndjson = jsonl.stringify(rows)
    assert(jsonl.count(ndjson) == 2)

    # Write and read a native .xlsx spreadsheet
    grid = csv.parse("Region,Units\nAPAC,120\nEMEA,85\n")
    book = xlsx.writeSheet("Sales", grid)
    file.writeBytes("sales.xlsx", book)

    loaded = xlsx.readSheet(file.readBytes("sales.xlsx"), "Sales")
    assert(loaded[1][0].asStr() == "APAC")
}
```

### TOML, YAML, XML, MessagePack, and CBOR

```up
import toml
import yaml
import xml
import msgpack
import cbor

func main() {
    cfg = toml.parse("port = 8080\n[db]\nhost = \"127.0.0.1\"\n")
    assert(cfg["db"]["host"].asStr() == "127.0.0.1")

    # Convert directly between formats through the shared Json value tree
    yamlText = yaml.stringify(cfg)
    fromYaml = yaml.parse(yamlText)
    assert(fromYaml["port"].asInt() == 8080)

    # Binary serialization
    packed = msgpack.encode(fromYaml)
    assert(msgpack.decode(packed)["port"].asInt() == 8080)

    cborBytes = cbor.encode(fromYaml)
    assert(cbor.decode(cborBytes)["db"]["host"].asStr() == "127.0.0.1")

    doc = xml.parse("<report id=\"7\"><title>Q4</title></report>")
    assert(doc["children"][0]["text"].asStr() == "Q4")
}
```
