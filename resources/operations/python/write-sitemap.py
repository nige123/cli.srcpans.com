# Copyright Nige Ltd. Author: Nigel Hamilton.
# uses: escape-html
def run(addresses):
    lines = [f"<url><loc>{operation('escape-html')(address)}</loc></url>\n" for address in addresses]
    opening = '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
    return opening + "".join(lines) + "</urlset>\n"
