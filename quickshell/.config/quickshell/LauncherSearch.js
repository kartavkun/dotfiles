.pragma library

function terms(query) {
    return query.toLowerCase().split(/\s+/).filter(Boolean);
}

function rank(query, title) {
    const name = title.toLowerCase();
    if (name === query) return 0;
    if (name.startsWith(query)) return 1;
    if (name.includes(query)) return 2;
    return 3;
}

function files(records, query, limit) {
    const words = terms(query);
    const matches = [];
    for (const record of records) {
        if (!words.every(word => record.search.includes(word))) continue;
        matches.push(record);
    }
    const needle = query.toLowerCase();
    return matches.sort((a, b) => rank(needle, a.title) - rank(needle, b.title)
        || (needle ? 0 : Number(b.directory) - Number(a.directory))
        || a.title.localeCompare(b.title)).slice(0, limit);
}

function calculate(input) {
    const expression = input.replace(/\s/g, "").replace(/,/g, ".")
        .replace(/×/g, "*").replace(/÷/g, "/").replace(/−/g, "-");
    if (expression.length > 160 || !/^[\d.+*/%()^-]+$/.test(expression)
        || !/[+*/%^()-]/.test(expression)) return null;

    const tokens = expression.match(/\d+(?:\.\d*)?|\.\d+|[+*/%^()-]/g) ?? [];
    if (tokens.join("") !== expression) return null;
    const precedence = { "+": 1, "-": 1, "*": 2, "/": 2, "%": 2, "^": 3 };
    let index = 0;

    function read(minimum) {
        const token = tokens[index++];
        let value;
        if (token === "+" || token === "-") {
            value = (token === "-" ? -1 : 1) * read(3);
        } else if (token === "(") {
            value = read(1);
            if (tokens[index++] !== ")") return NaN;
        } else {
            value = /^\d|^\.\d/.test(token ?? "") ? Number(token) : NaN;
        }

        while (precedence[tokens[index]] >= minimum) {
            const operator = tokens[index++];
            const right = read(precedence[operator] + (operator === "^" ? 0 : 1));
            switch (operator) {
            case "+": value += right; break;
            case "-": value -= right; break;
            case "*": value *= right; break;
            case "/": value /= right; break;
            case "%": value %= right; break;
            case "^": value **= right; break;
            }
        }
        return value;
    }

    const result = read(1);
    return index === tokens.length && Number.isFinite(result)
        ? String(Number(result.toPrecision(14))) : null;
}
