import yaml
import sys

def extract_cmd(file_path):
    print(file_path)
    with open(file_path,'r') as file:
        data = yaml.safe_load(file)
        command = data.get('rtl_cmds','')
        return command

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python extract_cmd.py <path_to_trr.yaml>")
        sys.exit(1)

file_path = sys.argv[1]
command = extract_cmd(file_path)
print(command)
