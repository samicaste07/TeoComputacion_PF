# comentario al inicio

x = 1
     # comentario con sangria rara: no cuenta para INDENT/DEDENT
if x == 1:

    # linea en blanco y comentario dentro del bloque
    y = 2
    if y == 2:
        z = 3
        if z == 3:
            print("tres niveles")
# aqui se cierran tres niveles a la vez (tres DEDENT)
print("fuera")
if x > 0:  # comentario al final de la linea
    print("comentario al final")
w = 0
while w < 2:
        w = w + 1     # sangria de 8 espacios: tambien es valida
print(w)
