using System;
using System.IO;
using System.Runtime.InteropServices;
using System.Threading;

public static class WebOSPlayback {
    [StructLayout(LayoutKind.Sequential, Pack=2)]
    struct Format {
        public ushort tag, channels;
        public uint rate, bytesPerSecond;
        public ushort align, bits, extra;
    }
    [StructLayout(LayoutKind.Sequential)]
    struct Header {
        public IntPtr data;
        public uint length, recorded;
        public IntPtr user;
        public uint flags, loops;
        public IntPtr next, reserved;
    }
    [DllImport("winmm.dll")] static extern int waveOutOpen(out IntPtr dev, uint id, ref Format format, IntPtr callback, IntPtr user, uint flags);
    [DllImport("winmm.dll")] static extern int waveOutPrepareHeader(IntPtr dev, IntPtr h, int size);
    [DllImport("winmm.dll")] static extern int waveOutUnprepareHeader(IntPtr dev, IntPtr h, int size);
    [DllImport("winmm.dll")] static extern int waveOutWrite(IntPtr dev, IntPtr h, int size);
    [DllImport("winmm.dll")] static extern int waveOutReset(IntPtr dev);
    [DllImport("winmm.dll")] static extern int waveOutClose(IntPtr dev);
    static void Check(int code) {
        if (code != 0) throw new IOException("Windows audio error " + code);
    }
    public static void Play() {
        Format f = new Format { tag=1, channels=2, rate=44100, bytesPerSecond=176400, align=4, bits=16 };
        IntPtr device;
        Check(waveOutOpen(out device, uint.MaxValue, ref f, IntPtr.Zero, IntPtr.Zero, 0));
        const int block = 3528; // 20 ms of stereo PCM
        int size = Marshal.SizeOf(typeof(Header));
        IntPtr[] buffers = new IntPtr[4];
        byte[] data = new byte[block];
        Stream input = Console.OpenStandardInput();
        try {
            for (int i=0; i<buffers.Length; i++) {
                IntPtr p = buffers[i] = Marshal.AllocHGlobal(size+block);
                Marshal.StructureToPtr(new Header {data=IntPtr.Add(p,size), length=block},p,false);
                Check(waveOutPrepareHeader(device,p,size));
            }
            for (int i=0; ; i=(i+1)%buffers.Length) {
                int pos=0;
                while (pos<block) {
                    int n=input.Read(data,pos,block-pos);
                    if (n==0) return;
                    pos+=n;
                }
                IntPtr p=buffers[i];
                int wait=0;
                while ((((Header)Marshal.PtrToStructure(p,typeof(Header))).flags & 16)!=0) {
                    if (++wait>500) throw new IOException("Audio endpoint stopped");
                    Thread.Sleep(2);
                }
                Marshal.Copy(data,0,IntPtr.Add(p,size),block);
                Check(waveOutWrite(device,p,size));
            }
        } finally {
            waveOutReset(device);
            foreach (IntPtr p in buffers) if (p!=IntPtr.Zero) {
                waveOutUnprepareHeader(device,p,size);
                Marshal.FreeHGlobal(p);
            }
            waveOutClose(device);
        }
    }
}
