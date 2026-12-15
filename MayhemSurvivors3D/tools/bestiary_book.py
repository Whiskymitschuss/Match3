"""Pack the native render sheets and short combat tips into the mobile guide."""
from pathlib import Path
from reportlab.pdfgen.canvas import Canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor

root=Path(__file__).resolve().parents[1]
pdfmetrics.registerFont(TTFont('Barlow',str(root/'assets/fonts/BarlowCondensed-Bold.ttf')))
tips=[
['Weiche dem Bodenstoß nach außen aus.','Bleib zwischen den Projektilen.','Tritt seitlich aus der Ankerbahn.'],
['Verlasse beide Achsen des Kreuzes.','Verlass das markierte Giftfeld.','Lass den Eisring vorbeiziehen.'],
['Wechsle früh die Seite der Schussbahn.','Nutze die Lücken im Splitterfächer.','Verlasse vor dem Sprung die Zielzone.'],
['Geh aus dem Fluchfeld und halte Abstand.','Beim Ansturm zur Seite, beim Stoß zurück.'],
['Weiche hinter seinen Rücken aus.','Lauf quer zur markierten Bahn.','Verlass den Nahbereich vor dem Schlag.'],
['Wechsle nach dem Ausholen die Richtung.','Pass durch eine Lücke im Fächer.','Halte Abstand zur Explosion.'],
['Tritt aus der langen Schussbahn.','Bleib aus dem Fluchfeld heraus.','Rechne beim Verfolgen mit Seitenschritten.'],
['Verlass den markierten Landepunkt.','Nutze die Pause nach dem Angriff.','Trenne ihn von verwundeten Gegnern.'],
['Verlasse das Zielgebiet sofort.','Achte auf den wachsenden Ring.','Weiche quer zur Rollbahn aus.'],
['Vermeide Treffer, die ihn heilen.','Erledige ihn vor der Verstärkung.','Geh durch eine Lücke im Feuerkreis.'],
['Weiche seitlich aus, sobald er ausholt.','Halte Abstand zum Projektilfächer.']]
out=root.parent/'Downloads/Mayhem-3D-Bestiarium-0.5.pdf'
out.parent.mkdir(exist_ok=True)
c=Canvas(str(out),pagesize=(960,594))
c.setTitle('Mayhem Survivors 3D  /  Bestiarium 0.5')
c.setAuthor('RF Worlds')
for i,row in enumerate(tips):
    c.setFillColor(HexColor('#142032'))
    c.rect(0,0,960,594,fill=1,stroke=0)
    c.drawImage('/tmp/cast%02d.jpg'%i,0,54,960,540)
    c.setFillColor(HexColor('#D6E4F6'))
    c.setFont('Barlow',14)
    for j,line in enumerate(row):
        assert c.stringWidth(line,'Barlow',14)<271,line
        c.drawCentredString(480+(j-(len(row)-1)*.5)*278,22,line)
    c.showPage()
c.save()
