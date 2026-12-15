function draw(n,    limit) {
    limit = int(2147483646 / n) * n
    do {
        seed = (16807 * seed) % 2147483647
    } while (seed - 1 >= limit)
    return (seed - 1) % n
}
BEGIN {
    if (!seed) seed = 20261215
    for (k = 6; k <= 10; k += 2) {
        count = 0
        while (count < 12) {
            for (j = 0; j < k; j++) label[j] = ""
            s = ""
            distinct = 0
            for (i = 0; i < 13; i++) {
                j = draw(k)
                if (label[j] == "") label[j] = substr("ABCDEFGHIJ", ++distinct, 1)
                if (i == 4) s = s "+"
                if (i == 8) s = s "="
                s = s label[j]
            }
            if (distinct == k && !(s in seen)) {
                print s
                seen[s] = 1
                count++
            }
        }
    }
}
