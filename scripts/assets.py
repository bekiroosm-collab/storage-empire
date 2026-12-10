import json, pathlib, urllib.request, shutil, sys
root=pathlib.Path("assets")
root.mkdir(exist_ok=True)
def get(url):
    req=urllib.request.Request(url,headers={"User-Agent":"StorageEmpireAssetBuild/0.1"})
    return urllib.request.urlopen(req,timeout=45)
def download(url,path):
    path.parent.mkdir(parents=True,exist_ok=True)
    with get(url) as src, path.open("wb") as out: shutil.copyfileobj(src,out)
def api(name):
    with get("https://api.polyhaven.com/files/"+name) as f: return json.load(f)
for key,name in [("floor","concrete_floor_02"),("wall","concrete_brick_wall_001"),("metal","corrugated_iron_02")]:
    try:
        a=api(name)
        for label,typ in [("diff","diff"),("nor","nor_gl")]:
            d=a[typ]["1k"]
            fmt=d.get("jpg") or d.get("png")
            if fmt and fmt.get("url"):
                download(fmt["url"],root/(key+"_"+label+".jpg"))
                print("Texture",key,label,flush=True)
    except Exception as e: print("Optional texture unavailable",name,e,flush=True)
for name in ["cardboard_box_01","wooden_crate_02"]:
    try:
        a=api(name)["gltf"]["1k"]["gltf"]
        dest=root/name/(name+".gltf")
        download(a["url"],dest)
        gltf=json.loads(dest.read_text())
        from urllib.parse import urljoin
        for section in ["buffers","images"]:
            for item in gltf.get(section,[]):
                uri=item.get("uri","")
                if uri and not uri.startswith("data:"):
                    download(urljoin(a["url"],uri),dest.parent/uri)
        print("Model",name,flush=True)
    except Exception as e:
        print("Optional model unavailable",name,e,flush=True)
        shutil.rmtree(root/name,ignore_errors=True)
