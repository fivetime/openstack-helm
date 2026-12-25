#!/usr/bin/env python3
{{/*
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

   http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
*/}}
"""Return once a Deployment has been replaced and is ready, or time is up.

The preStop of a driver agent slot: a release changes every slot at the same
moment and each recreates, so this one keeps running until the slot before
it is back. Called as: DEPLOYMENT SETTLE_SECONDS LIMIT_SECONDS.

It never fails: a pod that cannot ask stops as it did before.
"""
import json
import ssl
import sys
import time
import urllib.error
import urllib.request

ACCOUNT = '/var/run/secrets/kubernetes.io/serviceaccount'


def replaced_and_ready(deployment):
    spec, status = deployment['spec'], deployment.get('status', {})
    wanted = spec.get('replicas', 1)
    return (status.get('observedGeneration', 0) >=
            deployment['metadata']['generation'] and
            status.get('replicas', 0) == wanted and
            status.get('updatedReplicas', 0) == wanted and
            status.get('readyReplicas', 0) == wanted)


def main():
    name, settle, limit = sys.argv[1], float(sys.argv[2]), float(sys.argv[3])
    end = time.monotonic() + limit
    # The release reaches the other slot a moment before or after this one.
    time.sleep(min(settle, limit))
    try:
        namespace = open(ACCOUNT + '/namespace').read().strip()
        token = open(ACCOUNT + '/token').read().strip()
        context = ssl.create_default_context(cafile=ACCOUNT + '/ca.crt')
    except OSError as error:
        print('wait-for-slot: no service account: %s' % error)
        return
    request = urllib.request.Request(
        'https://kubernetes.default.svc/apis/apps/v1/namespaces/%s/'
        'deployments/%s' % (namespace, name),
        headers={'Authorization': 'Bearer ' + token})
    while time.monotonic() < end:
        try:
            with urllib.request.urlopen(request, timeout=5,
                                        context=context) as reply:
                if replaced_and_ready(json.load(reply)):
                    print('wait-for-slot: %s is ready' % name)
                    return
        except urllib.error.HTTPError as error:
            if 400 <= error.code < 500:
                # Not allowed or not there: waiting changes nothing.
                print('wait-for-slot: %s: %s' % (name, error))
                return
        except Exception as error:  # noqa: BLE001
            print('wait-for-slot: %s: %s' % (name, error))
        time.sleep(2)
    print('wait-for-slot: %s not ready in %d s' % (name, limit))


if __name__ == '__main__':
    try:
        main()
    except Exception as error:  # noqa: BLE001
        print('wait-for-slot: %s' % error)
