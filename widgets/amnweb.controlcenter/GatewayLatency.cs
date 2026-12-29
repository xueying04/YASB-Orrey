using System;
using System.Net;
using System.Net.NetworkInformation;
using System.Net.Sockets;
using System.Linq;

internal static class GatewayLatency
{
    // Only measure the router belonging to the active local adapter.
    private static void Main(string[] args)
    {
        IPAddress local;
        if (args.Length != 1 || !IPAddress.TryParse(args[0], out local)) return;
        try {
            foreach (var adapter in NetworkInterface.GetAllNetworkInterfaces()) {
                if (adapter.OperationalStatus != OperationalStatus.Up) continue;
                var info = adapter.GetIPProperties();
                if (!info.UnicastAddresses.Any(item => item.Address.Equals(local))) continue;
                var router = info.GatewayAddresses.FirstOrDefault(item =>
                    item.Address.AddressFamily == AddressFamily.InterNetwork &&
                    !item.Address.Equals(IPAddress.Any));
                if (router == null) return;
                using (var ping = new Ping()) {
                    var result = ping.Send(router.Address, 900);
                    if (result.Status == IPStatus.Success) Console.WriteLine(result.RoundtripTime);
                }
                return;
            }
        } catch (NetworkInformationException) {
            // The adapter may have disappeared during a network change.
        } catch (PingException) {
            // A missing reply is not a zero-millisecond measurement.
        }
    }
}
