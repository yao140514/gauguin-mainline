#!/usr/bin/env python3
import gi
gi.require_version('Qrtr', '1.0')
from gi.repository import Qrtr

print("Qrtr attrs:", [x for x in dir(Qrtr) if not x.startswith('_')])
for n in ['Node', 'Client', 'Bus', 'Service']:
    if hasattr(Qrtr, n):
        cls = getattr(Qrtr, n)
        print("=== %s methods ===" % n)
        print([m for m in dir(cls) if not m.startswith('_')])
print("Node.get_id?", Qrtr.Node.get_id.__doc__ if hasattr(Qrtr.Node, 'get_id') else 'no')
if hasattr(Qrtr, 'Client'):
    print("Client.new doc:", Qrtr.Client.new.__doc__ if hasattr(Qrtr.Client, 'new') else 'none')
if hasattr(Qrtr, 'Bus'):
    for m in ['new', 'get_node', 'peek_node', 'get_nodes', 'list_nodes', 'ensure_node']:
        if hasattr(Qrtr.Bus, m):
            print("Bus.%s:" % m, getattr(Qrtr.Bus, m).__doc__)
print("done")
