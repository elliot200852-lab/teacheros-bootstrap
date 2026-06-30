#!/usr/bin/env python3
"""依 Email 在 TeacherOS acl.yaml 找出該使用者的 workspace 分支。

用法：  python3 find_workspace.py <acl.yaml 路徑> <email>
輸出：  workspace/Teacher_<姓名>  或  main（管理員）  ；找不到則 exit 1、無輸出。
"""
import sys

def main():
    if len(sys.argv) < 3:
        sys.exit(2)
    acl_path, email = sys.argv[1], sys.argv[2].strip().lower()
    try:
        import yaml
    except ImportError:
        sys.exit(3)  # 沒有 pyyaml；呼叫端會優雅降級
    try:
        data = yaml.safe_load(open(acl_path, encoding="utf-8"))
    except OSError:
        sys.exit(1)

    roles = (data or {}).get("roles", {})
    person = None
    for group in roles.values():
        if not isinstance(group, list):
            continue
        for p in group:
            if str(p.get("email", "")).strip().lower() == email:
                person = p
                break
        if person:
            break
    if not person:
        sys.exit(1)

    ws = str(person.get("workspace", "")).rstrip("/")
    folder = ws.split("/")[-1] if ws else ""
    if folder.startswith("Teacher_"):
        print("workspace/" + folder)
    elif folder.startswith("Codeowner_"):
        print("main")            # 管理員直接在 main
    else:
        name = str(person.get("name", "")).split("（")[0].strip()
        if name:
            print("workspace/Teacher_" + name)
        else:
            sys.exit(1)

if __name__ == "__main__":
    main()
