# Lista los microfonos y muestra el nivel de entrada de cada uno.
# Con -Subir pone el predeterminado al maximo.
#
#   powershell -File microfono.ps1
#   powershell -File microfono.ps1 -Subir
#
# Nace del 23-ago: el dictado devolvia basura ("Alpario que hayan moneda")
# porque el microfono grababa a -47 dB de media. Whisper no oye palabras
# tan debiles y las inventa.

param([switch]$Subir)

$cs = @"
using System;
using System.Runtime.InteropServices;

[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDeviceEnumerator {
  int EnumAudioEndpoints(int dataFlow, int stateMask, out IMMDeviceCollection devices);
  int GetDefaultAudioEndpoint(int dataFlow, int role, out IMMDevice device);
}
[Guid("0BD7A1BE-7A1A-44DB-8397-CC5392387B5E"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDeviceCollection {
  int GetCount(out uint count);
  int Item(uint index, out IMMDevice device);
}
[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDevice {
  int Activate(ref Guid iid, int ctx, IntPtr act, [MarshalAs(UnmanagedType.IUnknown)] out object o);
  int OpenPropertyStore(int access, out IPropertyStore store);
  int GetId([MarshalAs(UnmanagedType.LPWStr)] out string id);
  int GetState(out int state);
}
[Guid("886d8eeb-8cf2-4446-8d02-cdba1dbdcf99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IPropertyStore {
  int GetCount(out int count);
  int GetAt(int i, out PROPERTYKEY key);
  int GetValue(ref PROPERTYKEY key, out PROPVARIANT val);
  int SetValue(ref PROPERTYKEY key, ref PROPVARIANT val);
  int Commit();
}
[StructLayout(LayoutKind.Sequential)]
struct PROPERTYKEY { public Guid fmtid; public int pid; }
[StructLayout(LayoutKind.Explicit)]
struct PROPVARIANT {
  [FieldOffset(0)] public short vt;
  [FieldOffset(8)] public IntPtr p;
}
[Guid("5CDF2C82-841E-4546-9722-0CF74078229A"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioEndpointVolume {
  int RegisterControlChangeNotify(IntPtr n);
  int UnregisterControlChangeNotify(IntPtr n);
  int GetChannelCount(out uint c);
  int SetMasterVolumeLevel(float level, ref Guid ctx);
  int SetMasterVolumeLevelScalar(float level, ref Guid ctx);
  int GetMasterVolumeLevel(out float level);
  int GetMasterVolumeLevelScalar(out float level);
}
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
class MMDeviceEnumeratorComObject { }

public class Mic {
  static Guid IID_VOL = new Guid("5CDF2C82-841E-4546-9722-0CF74078229A");
  static Guid CTX = Guid.Empty;
  static PROPERTYKEY PKEY_NAME = new PROPERTYKEY {
    fmtid = new Guid("a45c254e-df1c-4efd-8020-67d146a850e0"), pid = 14 };

  public static string Listar(bool subir) {
    var en = (IMMDeviceEnumerator)(new MMDeviceEnumeratorComObject());
    IMMDeviceCollection col;
    en.EnumAudioEndpoints(1, 1, out col);   // 1 = captura, 1 = activos
    uint n; col.GetCount(out n);
    IMMDevice def; en.GetDefaultAudioEndpoint(1, 0, out def);
    string idDef; def.GetId(out idDef);

    string res = "";
    for (uint i = 0; i < n; i++) {
      IMMDevice d; col.Item(i, out d);
      string id; d.GetId(out id);
      IPropertyStore ps; d.OpenPropertyStore(0, out ps);
      PROPVARIANT pv; ps.GetValue(ref PKEY_NAME, out pv);
      string nombre = pv.p != IntPtr.Zero ? Marshal.PtrToStringUni(pv.p) : "(sin nombre)";

      object o; d.Activate(ref IID_VOL, 1, IntPtr.Zero, out o);
      var vol = (IAudioEndpointVolume)o;
      float nivel; vol.GetMasterVolumeLevelScalar(out nivel);

      bool esDef = (id == idDef);
      if (subir && esDef && nivel < 1.0f) {
        vol.SetMasterVolumeLevelScalar(1.0f, ref CTX);
        vol.GetMasterVolumeLevelScalar(out nivel);
        res += "  SUBIDO -> ";
      } else {
        res += "           ";
      }
      res += (esDef ? "[PREDETERMINADO] " : "                 ")
           + nombre + "  nivel=" + Math.Round(nivel * 100) + "%\n";
    }
    return res;
  }
}
"@

Add-Type -TypeDefinition $cs -Language CSharp -ErrorAction Stop
Write-Output ([Mic]::Listar($Subir.IsPresent))
