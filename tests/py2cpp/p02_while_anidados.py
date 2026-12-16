# lazos while anidados (hasta tres niveles)
i = 1
total = 0
while i <= 4:
    j = 1
    while j <= i:
        total = total + i * j
        print(i * j)
        j = j + 1
    i = i + 1
print(total)

a = 0
cuenta = 0
while a < 3:
    b = 0
    while b < 3:
        c = 0
        while c < 3:
            cuenta = cuenta + 1
            c = c + 1
        b = b + 1
    a = a + 1
print(cuenta)
