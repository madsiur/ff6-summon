## output directory

The patched ROM will be copied here. The default ROM name is `rom-TIMESTAMP` where `TIMESTAMP` is the moment the ROM was generated, e.g. `rom-20261214_192422.smc`. To change this name you need to modify the following lines in `build.sh`:

```
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
OUTPUT="output/rom-${TIMESTAMP}.smc"
```

