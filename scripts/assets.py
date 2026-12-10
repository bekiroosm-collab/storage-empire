import json, pathlib, urllib.request, shutil, urllib.parse
from concurrent.futures import ThreadPoolExecutor
root=pathlib.Path("assets")
root.mkdir(exist_ok=True)
base="https://dl.polyhaven.org/file/ph-assets"
def request(url):
    return urllib.request.urlopen(urllib.request.Request(url,headers={"User-Agent":"StorageEmpireAssetBuild/0.3"}),timeout=30)
def download(url,path):
    path.parent.mkdir(parents=True,exist_ok=True)
    with request(url) as src,path.open("wb") as out: shutil.copyfileobj(src,out)
    if path.stat().st_size<100: raise ValueError("empty asset")
def try_download(urls,path):
    for url in urls:
        try:
            download(url,path)
            return url
        except Exception:
            path.unlink(missing_ok=True)
    raise RuntimeError("No working URL")
def listing(kind):
    try:
        with request("https://api.polyhaven.com/assets?t="+kind) as r: return json.load(r)
    except Exception as e:
        print("Asset listing unavailable",kind,e,flush=True)
        return {}
def choices(data,preferred,words):
    ans=list(preferred)
    for key,entry in data.items():
        if not isinstance(entry,dict): continue
        terms=(key+" "+str(entry.get("name",""))).lower()
        if any(word in terms for word in words) and key not in ans: ans.append(key)
    return ans[:7]
textures=listing("textures")
models=listing("models")
hdris=listing("hdris")
def texture(spec):
    key,preferred,words=spec
    for name in choices(textures,preferred,words):
        try:
            for label,typ in [("diff","diff"),("nor","nor_gl")]:
                urls=[f"{base}/Textures/jpg/{res}/{name}/{name}_{typ}_{res}.jpg" for res in ["2k","1k"]]
                try_download(urls,root/(key+"_"+label+".jpg"))
            print("Texture OK",key,name,flush=True); return
        except Exception:
            for label in ["diff","nor"]: (root/(key+"_"+label+".jpg")).unlink(missing_ok=True)
    print("Texture unavailable",key,flush=True)
def model(spec):
    alias,preferred,words=spec
    for name in choices(models,preferred,words):
        try:
            dest=root/alias/(alias+".gltf")
            urls=[f"{base}/Models/gltf/{res}/{name}/{name}_{res}.gltf" for res in ["1k","2k"]]
            modelurl=try_download(urls,dest)
            res=modelurl.split("/gltf/")[1].split("/")[0]
            gltf=json.loads(dest.read_text())
            for section in ["buffers","images"]:
                for item in gltf.get(section,[]):
                    uri=item.get("uri","")
                    if not uri or uri.startswith("data:"): continue
                    filename=pathlib.Path(urllib.parse.unquote(uri)).name
                    local=dest.parent/urllib.parse.unquote(uri)
                    if not local.resolve().is_relative_to(dest.parent.resolve()): raise ValueError("unsafe path")
                    candidates=[urllib.parse.urljoin(modelurl,uri),f"{base}/Models/gltf/{res}/{name}/{filename}"]
                    if section=="images":
                        candidates += [f"{base}/Models/{ext}/{res}/{name}/{filename}" for ext in ["jpg","png"]]
                    try_download(candidates,local)
            print("Model OK",alias,name,flush=True);return
        except Exception:
            shutil.rmtree(root/alias,ignore_errors=True)
    print("Model unavailable",alias,flush=True)
def sky():
    for name in choices(hdris,["industrial_sunset_02","industrial_sunset","small_hangar_01","kloppenheim_06_puresky"],["industrial","sunset","overcast"]):
        try:
            try_download([f"{base}/HDRIs/hdr/2k/{name}_2k.hdr",f"{base}/HDRIs/hdr/1k/{name}_1k.hdr"],root/"sky.hdr")
            print("HDRI OK",name,flush=True);return
        except Exception: pass
    print("HDRI unavailable",flush=True)
tex=[("floor",["concrete_floor_02"],["concrete floor","concrete_floor"]),("wall",["concrete_brick_wall_001","brick_wall_001","brick_wall_002"],["brick wall","brick_wall"]),("metal",["corrugated_iron_02"],["corrugated"])]
props=[("cardboard_box_01",["cardboard_box_01"],["cardboard"]),("wooden_crate_02",["wooden_crate_02"],["crate"]),("crate",["wooden_crate_02"],["crate"]),("chair",["wooden_chair_01","office_chair"],["chair","armchair"]),("tv",["television_01","tv_01"],["television","tv_"]),("radio",["radio_01"],["radio"]),("tool",["power_drill","toolbox"],["tool","drill"]),("watch",["antique_clock"],["clock","watch"]),("art",["picture_frame"],["picture_frame","vase"]),("book",["books_01","book_01"],["book"]),("tech",["computer_keyboard","laptop"],["computer","keyboard","laptop"]),("camera",["camera_01"],["camera"]),("collect",["antique_vase","ceramic_vase_01"],["vase","guitar"]),("pallet",["wooden_pallet","pallet_01"],["pallet"]),("barrel",["barrel_01","metal_barrel"],["barrel"]),("bench",["wooden_bench","park_bench"],["bench"])]
props += [
("bike",["bicycle_01","bicycle"],["bicycle","bike"]),("suitcase",["suitcase_01","old_suitcase"],["suitcase","luggage"]),("table",["wooden_table_01","wooden_table"],["wooden_table","desk"]),("toolbox",["toolbox_01","tool_box"],["toolbox","tool_box"]),("speaker",["speaker_01"],["speaker"]),("vacuum",["vacuum_cleaner"],["vacuum"]),("bag",["garbage_bag","duffel_bag"],["bag","sack"]),("lamp",["table_lamp_01","desk_lamp"],["table_lamp","desk_lamp"]),("tote",["plastic_crate_01","plastic_box"],["plastic_crate","plastic_box"]),("typewriter",["typewriter_01"],["typewriter"]),("guitar",["acoustic_guitar_01","guitar_01"],["guitar"]),("mattress",["mattress_01"],["mattress","bed"])]
with ThreadPoolExecutor(max_workers=12) as pool:
    tasks=[pool.submit(texture,t) for t in tex]+[pool.submit(model,p) for p in props]+[pool.submit(sky)]
    for task in tasks:
        try: task.result()
        except Exception as e: print("Optional asset error",e,flush=True)

# Rigged CC0 civilian characters. Validate binary glTF and report actual animation names.
def human(alias,url):
    p=root/"people"/(alias+".glb")
    try:
        download(url,p)
        import struct
        with p.open("rb") as f:
            head=f.read(12)
            if head[:4]!=b"glTF": raise ValueError("not GLB")
            length,kind=struct.unpack("<II",f.read(8))
            if kind!=0x4E4F534A: raise ValueError("no JSON chunk")
            data=json.loads(f.read(length))
        names=[a.get("name","animation") for a in data.get("animations",[])]
        if not data.get("skins") or not names: raise ValueError("not animated/skinned")
        print("HUMAN OK",alias,p.stat().st_size,names,flush=True)
    except Exception as e:
        p.unlink(missing_ok=True)
        print("HUMAN unavailable",alias,e,flush=True)
with ThreadPoolExecutor(max_workers=3) as pool:
    tasks=[
        pool.submit(human,"casual","https://tevy.dev/models/casual-walker/v1/lod0.glb"),
        pool.submit(human,"hiker","https://tevy.dev/models/hiker/v1/lod0.glb"),
        pool.submit(human,"fallback","https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Assets/main/Models/CesiumMan/glTF-Binary/CesiumMan.glb")]
    for task in tasks: task.result()
