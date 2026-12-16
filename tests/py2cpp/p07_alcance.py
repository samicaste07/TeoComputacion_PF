# variables asignadas por primera vez dentro de un if o un while y usadas
# fuera: en C++ deben declararse antes del bloque
n = 3
if n > 2:
    mayor = 1
else:
    mayor = 0
print(mayor)

i = 0
while i < 3:
    ultimo = i * 10
    i = i + 1
print(ultimo)

if n == 3:
    dentro = 2.5
    if dentro > 1:
        mas_dentro = True
        print(mas_dentro)
print(dentro)
