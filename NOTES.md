# Notes

For playing the totally legal copy of Persona 5 Royal, add `PROTON_DISABLE_LSTEAMCLIENT=1 WINEDLLOVERRIDES="steamclient64.dll,steam_api64.dll,winmm.dll,dinput8=n,b"` to the launch options. EDIT: ALSO WORKS FOR PERSONA 4 GOLDEN!!! No need for `dinput8` there.

For Persona 3 Reload, add `VKD3D_CONFIG=no_descriptor_heap PROTON_DISABLE_LSTEAMCLIENT=1 WINEDLLOVERRIDES="steamclient64.dll,steam_api64.dll,winmm.dll=n,b"`

Slow Damage doesn't work with `dxvk`, add `PROTON_USE_WINED3D=1`
