import AppKit
let names = ["wisp","ember","fire","sparks","smoke","ash","exit","eye","dart","rod","rope","crack","wood","stone","chalk","iron","rust","rubble","water","murky","ice","glass","mglass","lava","wet","steam","frost","shards","flakes","scrap","branch","fern","flowers","moss","sand","dust","air","wisp-original","wood-original"]
let labels = ["wisp":"Nib","mglass":"Molten glass","murky":"Murky water","flakes":"Rust flakes","wood-original":"Wood · alternate","wisp-original":"Wisp · alternate","air":"Air · empty"]
let base = "concepts/sprites/"
func canvas(_ w:Int,_ h:Int,_ file:String,_ draw:()->Void) throws {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:w,pixelsHigh:h,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:bitmap)!
    NSGraphicsContext.current!.imageInterpolation = .high
    NSColor.clear.setFill()
    NSRect(x:0,y:0,width:w,height:h).fill(using:.copy)
    draw()
    NSGraphicsContext.current = nil
    try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:base+file))
}
for name in names {
    try canvas(256,256,"png/"+name+".png"){
        let image = NSImage(contentsOfFile:base+"svg/"+name+".svg")!
        image.draw(in:NSRect(x:0,y:0,width:256,height:256))
    }
}
try canvas(1320,1524,"catalog.png"){
    NSColor(srgbRed:253/255,green:241/255,blue:223/255,alpha:1).setFill()
    NSRect(x:0,y:0,width:1320,height:1524).fill()
    for (index,name) in names.enumerated(){
        let x = CGFloat(58+(index%6)*212),y = CGFloat(1346-(index/6)*211)
        let rect = NSRect(x:x,y:y,width:144,height:144)
        let edge = NSBezierPath(rect:rect)
        edge.lineWidth = 2
        NSColor(srgbRed:229/255,green:211/255,blue:186/255,alpha:1).setStroke()
        edge.stroke()
        NSImage(contentsOfFile:base+"png/"+name+".png")!.draw(in:rect)
        let text = (labels[name] ?? name.capitalized) as NSString
        let style:[NSAttributedString.Key:Any] = [.font:NSFont.systemFont(ofSize:21,weight:.medium),.foregroundColor:NSColor(srgbRed:31/255,green:26/255,blue:25/255,alpha:1)]
        text.draw(at:NSPoint(x:x+72-text.size(withAttributes:style).width/2,y:y-34),withAttributes:style)
    }
}

let raw=try Data(contentsOf:URL(fileURLWithPath:base+"states.json"))
let states=try JSONDecoder().decode([String:[String:String]].self,from:raw)
let keys=String(decoding:raw,as:UTF8.self).split(separator:"\n")
func order(_ key:String,_ indent:Int)->Int {
    keys.firstIndex(where:{$0.hasPrefix(String(repeating:" ",count:indent)+"\""+key+"\"")}) ?? 0
}
func filePath(_ key:String,_ kind:String)->String{
    let parts=key.split(separator:"/")
    return (parts.count>1 ? "states/" : "")+kind+"/"+String(parts.last!)+"."+kind
}
for file in try FileManager.default.contentsOfDirectory(atPath:base+"states/svg") where file.hasSuffix(".svg") {
    try canvas(256,256,"states/png/"+String(file.dropLast(4))+".png"){
        let image=NSImage(contentsOfFile:base+"states/svg/"+file)!
        image.draw(in:NSRect(x:0,y:0,width:256,height:256))
    }
}
func label(_ text:String,_ x:CGFloat,_ y:CGFloat,_ size:CGFloat,_ heavy:Bool=false){
    let style:[NSAttributedString.Key:Any] = [.font:NSFont.systemFont(ofSize:size,weight:heavy ? .semibold : .medium),.foregroundColor:NSColor(srgbRed:31/255,green:26/255,blue:25/255,alpha:1)]
    (text as NSString).draw(at:NSPoint(x:heavy ? x : x-(text as NSString).size(withAttributes:style).width/2,y:y),withAttributes:style)
}
func stateSheet(_ file:String,_ rows:[String]) throws {
    let height=rows.count*202+40
    try canvas(1460,height,file){
        NSColor(srgbRed:253/255,green:241/255,blue:223/255,alpha:1).setFill()
        NSRect(x:0,y:0,width:1460,height:height).fill()
        for (i,name) in rows.enumerated(){
            let y=CGFloat(height-165-i*202)
            label(name=="wisp" ? "Nib" : name.capitalized,28,y+53,28,true)
            let row=states[name]!
            let start=keys.firstIndex(where:{$0.hasPrefix("  \""+name+"\"")})!
            let names=row.keys.sorted { a,b in
                let sub=keys[start...]
                return sub.firstIndex(where:{$0.hasPrefix("    \""+a+"\"")})! < sub.firstIndex(where:{$0.hasPrefix("    \""+b+"\"")})!
            }
            for (j,key) in names.enumerated(){
                let x=CGFloat(176+j*182)
                let rect=NSRect(x:x,y:y,width:144,height:144)
                NSColor(srgbRed:229/255,green:211/255,blue:186/255,alpha:1).setStroke()
                NSBezierPath(rect:rect).stroke()
                NSImage(contentsOfFile:base+filePath(row[key]!,"png"))!.draw(in:rect)
                label(key.capitalized,x+72,y-32,22)
            }
        }
    }
}
let rows=states.keys.sorted{order($0,2)<order($1,2)}
try stateSheet("states.png",Array(rows.prefix(6)))
try stateSheet("states/elements.png",Array(rows[6..<12]))
try stateSheet("states/objects.png",Array(rows.suffix(6)))

let editions=try JSONDecoder().decode([String:[String]].self,from:Data(contentsOf:URL(fileURLWithPath:base+"editions.json")))
func location(_ ref:String, _ type:String)->String{
    let p=ref.split(separator:"/")
    return (p.dropLast()+[Substring(type),p.last!]).joined(separator:"/")+"."+type
}
for refs in editions.values{
    for file in refs.dropFirst(){
        try canvas(256,256,location(file,"png")){
            NSImage(contentsOfFile:base+location(file,"svg"))!.draw(in:NSRect(x:0,y:0,width:256,height:256))
        }
    }
}
func variants(_ file:String,_ columns:[[String]],_ size:Int) throws {
    let height=(columns[0].count*(size+54))+30
    let width=(size*3+40)*columns.count
    try canvas(width,height,file){
        NSColor(srgbRed:253/255,green:241/255,blue:223/255,alpha:1).setFill()
        NSRect(x:0,y:0,width:width,height:height).fill()
        for (k,keys) in columns.enumerated(){
            for (i,name) in keys.enumerated(){
                let x=20+k*(size*3+40),y=height-(i+1)*(size+54)
                for (j,ref) in editions[name]!.enumerated(){
                    let r=NSRect(x:x+j*size,y:y,width:size,height:size)
                    NSColor(srgbRed:229/255,green:211/255,blue:186/255,alpha:1).setStroke()
                    NSBezierPath(rect:r).stroke()
                    NSImage(contentsOfFile:base+location(ref,"png"))!.draw(in:r)
                }
                label((labels[name] ?? String(name.split(separator:"/").last!).replacingOccurrences(of:"-",with:" ").capitalized),CGFloat(x+3*size/2),CGFloat(y-30),20)
            }
        }
    }
}
try variants("variations.png",[
 ["wood","glass","water","lava","iron","stone"],
 ["states/wood-frozen","states/glass-cracked","states/water-boiling","states/lava-cooling","rust","states/stone-heated"],
 ["states/wood-burning","mglass","ice","states/lava-cooled","scrap","rubble"]],134)
let all=editions.keys.filter{$0 != "air"}.sorted()
for i in 0..<2 {
    let part=Array(all.dropFirst(i*44).prefix(44))
    try variants("variants/study-"+String(i+1)+".png",(0..<4).map{Array(part.dropFirst($0*11).prefix(11))},83)
}

let fuel = ["wood","branch","flowers","fern","moss","rope"]
try variants("thermal.png",[fuel,fuel.map{"states/"+$0+"-burning"},fuel.map{"states/"+$0+"-frozen"}],112)
let solids = ["wood","glass","stone","iron","rod","water","murky"]
try variants("frozen.png",[solids,solids.map{"states/"+$0+(["water","murky"].contains($0) ? "-freezing" : "-frozen")}],112)
