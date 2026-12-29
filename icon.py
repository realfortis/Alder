from PIL import Image, ImageDraw
from pathlib import Path
dest=Path('build/AppIcon.iconset')
dest.mkdir(exist_ok=True)
def render(menu=False):
    im=Image.new('RGBA',(1024,1024))
    d=ImageDraw.Draw(im)
    if not menu:
        d.rounded_rectangle((84,84,940,940),195,'#103941')
        for y in range(128,896):
            w=min(380, int((y-128)*1.6),int((896-y)*1.6))
            d.line((512-w,y,512+w,y),(23,75,80,255))
    for k in range(3):
        y=215+185*k
        w=166+53*k
        d.polygon([(512,y),(512+w,y+180),(512+w-69,y+238),(512,y+119),(512-w+69,y+238),(512-w,y+180)],fill='black' if menu else ['#ffdf91','#99f3cc','#48cca7'][k])
    return im
im=render()
for n in [16,32,128,256,512]:
    for scale in (1,2):
        im.resize((n*scale,)*2,Image.Resampling.LANCZOS).save(dest/f"icon_{n}x{n}{'@2x' if scale==2 else ''}.png")
for scale in (1,2):
    m=Image.new('RGBA',(26*scale,20*scale))
    m.paste(render(True).resize((26*scale,)*2,Image.Resampling.LANCZOS),(0,-3*scale))
    m.save("build/MenuBarIcon"+('@2x' if scale==2 else '')+'.png')
im.save('build/AppIcon.icns',format='ICNS')
from shutil import copyfile
copyfile("build/MenuBarIcon@2x.png","build/BrandMark.png")
