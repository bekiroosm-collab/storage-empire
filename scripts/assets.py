import json, pathlib, urllib.request, shutil, urllib.parse
root=pathlib.Path("assets")
root.mkdir(exist_ok=True)
bases=["https://dl.polyhaven.org/file/ph-assets","https://dl.polyhaven.org/file/ph-assets"]
def download(url,path):
    req=urllib.request.Request(url,headers={"User-Agent":"StorageEmpireAssetBuild/0.1"})
    path.parent.mkdir(parents=True,exist_ok=True)
    with urllib.request.urlopen(req,timeout=35) as src, path.open("wb") as out: shutil.copyfileobj(src,out)
def try_download(urls,path):
    errors=[]
    for url in urls:
        try:
            download(url,path)
            if path.stat().st_size<100: raise ValueError("empty file")
            return url
        except Exception as e:
            errors.append(str(e))
            path.unlink(missing_ok=True)
    raise RuntimeError("; ".join(errors))
base=bases[0]
for key,name in [("floor","concrete_floor_02"),("wall","concrete_brick_wall_001"),("metal","corrugated_iron_02")]:
    for label,typ in [("diff","diff"),("nor","nor_gl")]:
        try:
            urls=[f"{base}/Textures/jpg/{res}/{name}/{name}_{typ}_{res}.jpg" for res in ["2k","1k","4k"]]
            try_download(urls,root/(key+"_"+label+".jpg"))
            print("Texture",key,label,flush=True)
        except Exception as e: print("Optional texture unavailable",name,typ,e,flush=True)
for name in ["cardboard_box_01","wooden_crate_02","wooden_chair_01","television_01"]:
    try:
        dest=root/name/(name+".gltf")
        urls=[f"{base}/Models/gltf/{res}/{name}/{name}_{res}.gltf" for res in ["1k","2k","4k"]]
        modelurl=try_download(urls,dest)
        res=modelurl.split("/gltf/")[1].split("/")[0]
        gltf=json.loads(dest.read_text())
        for section in ["buffers","images"]:
            for item in gltf.get(section,[]):
                uri=item.get("uri","")
                if not uri or uri.startswith("data:"): continue
                filename=pathlib.Path(urllib.parse.unquote(uri)).name
                local=dest.parent/urllib.parse.unquote(uri)
                if not local.resolve().is_relative_to(dest.parent.resolve()): raise ValueError("unsafe asset path")
                candidates=[urllib.parse.urljoin(modelurl,uri),f"{base}/Models/gltf/{res}/{name}/{filename}"]
                if section=="images":
                    candidates += [f"{base}/Models/{ext}/{res}/{name}/{filename}" for ext in ["jpg","png"]]
                try_download(candidates,local)
        print("Model",name,flush=True)
    except Exception as e:
        print("Optional model unavailable",name,e,flush=True)
        shutil.rmtree(root/name,ignore_errors=True)
