Bilkul! Let's understand this topic as if I am your Indian instructor teaching you in a Red Hat DO282 / OpenShift classroom.

I'll use **simple English + Hindi (Hinglish)**, real-life examples, and practical OpenShift scenarios. I won't just translate the technical words; I'll explain what they actually mean, why we need them, and how they work.

You can also use ChatGPT's **Read Aloud** option to listen to this explanation like a classroom lecture.

# **Chapter: Introduction to Open Virtual Network (OVN)**

## **1. First, understand the basic problem. Why do we need OVN?**

Imagine you have an office building with 3 floors.

- Floor 1 has 10 employees.
- Floor 2 has 20 employees.
- Floor 3 has 15 employees.

All employees are connected through physical network cables and switches.

Now, suppose you want:

- Employees on Floor 1 to communicate with Floor 2.
- HR to communicate with everyone.
- Finance employees to communicate only with Finance.
- Visitors to access the internet but not internal company data.

Can you achieve all this simply by connecting computers with cables?

Not easily. You need some intelligence in your network to control who can communicate with whom.

**Exactly the same problem exists in OpenShift.**

OpenShift has multiple worker nodes, and every node can run multiple pods.

For example:

[Transforming WebSphere to Open Liberty on OpenShift: An Operations point of view — Part 3: A simplified overview of OCP | by Karri Carlson-Neumann | AI Enterprise Engineering | Medium](https://cxt.ebundletools.com/__ext__/images.openai.com/static-rsc-4/oz0qjRaN-7ioYqEIfeah6oUpfMRq7YHmHCISg-rkf3FJU-IOGmCCMWgQPDQkRL6UEvwVW90-nRpzZOP4KHVWdv3GgM7vrEKc4FuSPX5FkrU5xF_dhHFjBOBBPUH1Q6ZB7zGHYsFE0zfMfkdICTepZ8D4x86B-7mRCmzCxfSWFwI?purpose=inline)

[medium.com](https://medium.com/hybrid-cloud-engineering/transforming-websphere-to-open-liberty-on-openshift-an-operations-point-of-view-part-3-a-42b0129d12c4?utm_source=chatgpt.com)

Imagine:

- Worker Node 1 → Pod A, Pod B
- Worker Node 2 → Pod C, Pod D
- Worker Node 3 → Pod E, Pod F

Now, all these pods need to communicate with each other.

But we also need:

1. Pod-to-pod communication.
2. Pod-to-service communication.
3. Network security (who can talk to whom).
4. External connectivity (internet or outside users).
5. IP address allocation.

The physical network alone cannot conveniently manage all these requirements.

**This is where OVN comes into the picture.**

In simple Hindi:

Physical network sirf basic connectivity provide karta hai. Lekin OpenShift ko ek intelligent network chahiye jo decide kare ki kaunsa pod kisse communicate karega, kaunse traffic ko allow ya block karna hai, aur traffic ko kis direction mein bhejna hai.

That intelligent logical networking layer is provided by OVN.

## **2. What is OVN (Open Virtual Network)?**

[Chapter 25. OVN-Kubernetes network plugin | Networking | OpenShift Container Platform | 4.13 | Red Hat Documentation](https://cxt.ebundletools.com/__ext__/images.openai.com/static-rsc-4/LjtO8fCePt264QtvTugouQGAmEzQbfcXwdksfTXZSYuLbqB_FHXsRyRwEqMNhOfzIgMwzwpsI0QKTUw8APm-tDbVb4dbuZFXePGUa_xKFUyVBQNZ1oKRlY5IuDXMQpeN-zd6Tw5VUfLLspRwzgK0b0EH-cCVVSq1F3wrPMUbaGE?purpose=inline)

[docs.redhat.com](https://docs.redhat.com/en/documentation/openshift_container_platform/4.13/html/networking/ovn-kubernetes-network-plugin?utm_source=chatgpt.com)

OVN stands for **Open Virtual Network**.

Think of OVN as a virtual network manager.

It creates virtual switches, virtual routers and virtual connections on top of your existing physical network.

Let's understand with a real-life example.

Imagine you have a physical office building.

**Physical network (Underlay)**

[Topology Diagrams là gì? - Có mấy loại Topology Diagrams?](https://cxt.ebundletools.com/__ext__/images.openai.com/static-rsc-4/06g3bvO6W4hrp50ymfxcuVGpzRzzxFQE8KPYluDH0GCqDiOnyIgBXR8f17dhgUxob4Um2yE3ODIjOd8gFpHvHvDjHtFKtBz-XnWvnuhOYthBG97jH4SWCx9MPvRHJbyCo90J-p2-o0Q8urgQOdNk_ekFwufILgZSh5avvpmhFk8?purpose=inline)

[nguyensangnetwork.blogspot.com](https://nguyensangnetwork.blogspot.com/2017/08/topology-diagrams-la-gi-co-may-loai.html?utm_source=chatgpt.com)

Real cables, physical switches, network cards and servers.

**Logical network (Overlay)**

[NSX-T vs NSX-V Differences and Similarities - Virtualization Howto](https://cxt.ebundletools.com/__ext__/images.openai.com/static-rsc-4/SZrX8tA4t8b3nL2VB9tW_D9RZX6nVoRmMv3Dk5oE17rJEIio36PpI_-gp35np43jxeAr6VXbkgloB-aliM--G0NdOMD1pHlUtegxlYR0ywQ3fIKJQOm02HBMMPVliMTeTlHoRjY4JV4YHp2yVRsshe70DYIGR-kFz5877e66on8?purpose=inline)

[virtualizationhowto.com](https://www.virtualizationhowto.com/2019/12/nsx-t-vs-nsx-v-differences-and-similarities/?utm_source=chatgpt.com)

Virtual networks created using software, independent of the physical network layout.

Suppose your company has only one physical building, but you create three virtual departments:

- HR Network
- Finance Network
- IT Network

All three departments use the same physical infrastructure, but logically they are separated.

Similarly, OVN creates separate logical networking structures for OpenShift workloads.

**Remember these two words:**

| Term     | Simple meaning                                   |
| -------- | ------------------------------------------------ |
| Underlay | Actual physical network                          |
| Overlay  | Virtual network built on top of physical network |

Hindi mein:

Underlay matlab asli road, cables aur physical infrastructure.

Overlay matlab usi road ke upar software ki madad se banaya gaya virtual traffic management system.

## **3. OVN, OVS and OpenFlow – What is the difference?**

This is very important for your Red Hat examination.

Your study material says:

"OVN uses OVS as the underlying forwarding engine."

Let's break it down.

**OVN – Open Virtual Network**

Decides how the logical network should behave.

Programs forwarding instructions

**OVS – Open vSwitch**

Actually forwards network packets according to the rules.

Uses

**OpenFlow Rules**

Instructions that control how packets are forwarded, allowed or dropped.

Let's take a simple example.

Suppose Pod A wants to send data to Pod B.

- OVN decides the logical networking rules.
- OVS implements those rules and forwards packets.
- OpenFlow provides the flow rules that tell OVS what to do with packets.

Think like this:

| Technology | Real-life example                          |
| ---------- | ------------------------------------------ |
| OVN        | Traffic management authority               |
| OVS        | Traffic police managing the actual traffic |
| OpenFlow   | Instructions given to traffic police       |

**Important exam point:**

OVS alone can forward packets, but administrators would need to configure and manage forwarding rules themselves.

OVN makes this easier by providing a centralized logical configuration and automatically programming the OVS instances across the cluster.

## **4. What is a Control Plane and Data Plane?**

This is one of the most important concepts in OVN architecture.

First, understand this example.

Imagine Indian Railways.

There are two different activities:

**Activity 1: Planning**

Railway authorities decide:

- Which train will run?
- Which route will it take?
- Which platform will it use?
- What will be the schedule?

**Activity 2: Execution**

The actual train runs on the tracks according to those instructions.

Similarly, networking has two major parts.

**Control Plane**

It decides what should happen.

For example:

- Which pod belongs to which network?
- Which IP address should be used?
- Which traffic should be allowed?
- Where should packets go?

**Data Plane**

It actually handles the network packets.

For example:

- Receives packets.
- Checks forwarding rules.
- Forwards packets.
- Drops packets when required.

**Control Plane = Brain**

Decides and manages networking behaviour.

**Data Plane = Hands and Legs**

Actually forwards network traffic according to instructions.

Now remember this sentence from your material:

"OVN uses a centralized control plane with distributed data plane execution."

What does this mean?

- Centralized control plane: Network configuration is managed centrally.
- Distributed data plane: Actual packet forwarding happens across individual cluster nodes.

Hindi mein: Dimaag ek central jagah se planning karta hai, lekin kaam har node par locally execute hota hai.

This makes the network scalable and efficient.

# **5. OVN Architecture – The four important components**

Now we are entering the most important technical section.

There are four main components you must remember:

1. NBDB
2. ovn-northd
3. SBDB
4. ovn-controller

[Openstack-Ansible Multi-Node OVN Deployment | Satish Patel](https://cxt.ebundletools.com/__ext__/images.openai.com/static-rsc-4/fCbVN3rzlEavOvk1AF9KXWeGPO5Ngl1gOVLHyNyOSLE5s35872BypsxzN51IC76n3NRHFcgTjCHqWlK2hBBF1OYTbc6DOqVrt9WSPz0c29krEZ2IlRx5s92D5QDa2uRueYOhHCbYuBIHsxSP6fWBGauwt-7fzbjZsZcdRuwc5A4?purpose=inline)

[satishdotpatel.github.io](https://satishdotpatel.github.io/openstack-ansible-multinode-ovn/?utm_source=chatgpt.com)

Let's understand them one by one.

## **A. NBDB – Northbound Database**

Full form: Northbound Database.

Imagine the OpenShift administrator wants to create a new network.

The administrator tells OpenShift:

- Create a logical switch.
- Create a logical router.
- Assign IP addresses.
- Apply network policies.

These are high-level networking requirements.

NBDB stores these logical network configurations.

Think of NBDB as a planning register.

**Simple definition:** NBDB stores what the network should look like.

Remember: OpenShift is the Cloud Management System (CMS) for OVN-Kubernetes.

## **B. ovn-northd**

This is the translator.

Imagine you tell a civil engineer:

"Build a road connecting Building A and Building B."

The engineer converts your requirement into an actual construction plan.

Similarly:

- NBDB contains high-level logical network configuration.
- ovn-northd reads that configuration.
- It converts the configuration into logical flows.
- It populates the Southbound Database.

**Simple definition:** ovn-northd translates logical network configuration into instructions for the infrastructure.

## **C. SBDB – Southbound Database**

Full form: Southbound Database.

Now the translated information needs to reach the actual cluster nodes.

SBDB contains information such as:

- Runtime network state.
- Port bindings.
- Logical flow information.

Think of SBDB as the distribution register containing the instructions that need to be implemented.

**Simple definition:** SBDB stores the information needed by individual nodes to implement the network.

## **D. ovn-controller**

This component runs on every cluster node.

This is very important.

Suppose you have 5 worker nodes.

Each worker node has its own ovn-controller.

What does it do?

1. Reads information from SBDB.
2. Programs the local OVS instance.
3. Installs the necessary OpenFlow rules.
4. Sends status updates.

Think of it as the local execution manager.

**Simple definition:** ovn-controller makes sure that each node's OVS follows the networking instructions.

### **Complete architecture – remember this flow**

**OpenShift (CMS)**

Administrator creates networking requirements.

**NBDB**

Stores logical network configuration.

**ovn-northd**

Translates logical configuration into logical flows.

**SBDB**

Stores runtime state and flow information.

**ovn-controller on every node**

Reads SBDB and configures local OVS.

**Local OVS + OpenFlow**

Actually forwards the packets.

**Exam shortcut:**

NBDB → ovn-northd → SBDB → ovn-controller → OVS.

Remember this sequence!

# **6. OVN Logical Constructs – Switches, Routers and Ports**

Now we will understand the networking objects.

First, understand two networking layers.

- Layer 2 (L2): Communication within the same local network, primarily using MAC addresses.
- Layer 3 (L3): Communication between different IP networks, using IP routing.

Think about your home.

All devices connected to the same Wi-Fi network can communicate within that network.

But when you want to communicate with another network or the internet, a router is involved.

That's the basic difference.

## **A. L2 Logical Objects**

There are three important L2 objects.

### **1. Logical Switch (LS)**

Imagine a normal physical switch in your office.

It connects multiple computers within the same network.

Similarly, an OVN logical switch connects logical network endpoints.

For example:

[Computer Networking 101 · wonderfly](https://cxt.ebundletools.com/__ext__/images.openai.com/static-rsc-4/NlEnUQNV1TosVwdh_PBFpUPYIa4vCb3KorjSel-acsuq9W4FBJ1xpCynSzikpimHwtD19IWQbK77PLc-cZT4WJRI8uIvQx-yD6VZ5JMSe2OGiOXSNLmqpXjOtl5Rdw-EawmOVCl3Pr7ylR8knrI3_Aqn9QnSRdRpp4i7-B4pfnM?purpose=inline)

[wonderfly.github.io](https://wonderfly.github.io/cs-basics/2019/03/09/networking-101/?utm_source=chatgpt.com)

Pod A, Pod B and Pod C are connected to the same logical switch.

**Remember:** Logical switch = L2 broadcast domain.

In simple language: Ek virtual switch jo same logical network ke devices ko connect karta hai.

### **2. Logical Switch Port (LSP)**

Now imagine your physical switch has multiple ports.

You connect:

- Computer A to Port 1.
- Computer B to Port 2.
- Computer C to Port 3.

Similarly, a Logical Switch Port connects an endpoint or a router to a logical switch.

For example:

- Pod A connects through one LSP.
- Pod B connects through another LSP.
- Router connects through a special LSP.

Important: When an LSP connects to a router, its type is set to `router`.

### **3. Localnet Port**

This is slightly different.

Suppose you have a virtual network in OpenShift, but you want to connect it to the actual physical network.

You need a connection between your logical network and physical network.

That's what a Localnet Port provides.

For example:

Your OpenShift logical network needs to communicate with a physical VLAN in your data centre.

Localnet port provides that connection.

**Remember:**

- LSP = Connects endpoints to logical switches.
- Localnet port = Connects logical switches to physical networks.

## **B. L3 Logical Objects**

Now let's understand routers.

### **1. Logical Router (LR)**

Suppose you have two different networks:

**Blue Network**

`192.168.1.0/24`

**Logical Router**

**Red Network**

`192.168.2.0/24`

Can devices from the Blue Network communicate with devices from the Red Network?

They need routing between the two IP networks.

A Logical Router provides this Layer 3 routing functionality.

**Remember:** Logical Router = Connects different logical IP networks.

### **2. Logical Router Port (LRP)**

A router needs interfaces to connect to different networks.

Imagine a physical router with two interfaces:

- Interface 1: 192.168.1.1
- Interface 2: 192.168.2.1

These interfaces allow the router to communicate with both networks.

Similarly, a Logical Router Port connects a logical router to a logical switch and carries IP addressing information.

**Remember:** LRP = Interface of a logical router.

### **3. Distributed Gateway Port**

This is a special logical router port.

Its job is to handle certain traffic that moves between the cluster and external networks.

Two important terms:

**North-South traffic:** Traffic entering or leaving the cluster.

Examples:

- External user accessing an application hosted in OpenShift.
- Pod accessing an external server or internet.

**East-West traffic:** Traffic moving internally between workloads.

Examples:

- Pod A communicating with Pod B.
- Application frontend communicating with backend.

The distributed gateway port supports centralized gateway functions, including NAT and load balancing, on a designated node (chassis).

**Remember:** Distributed gateway port = Special gateway attachment for external connectivity and centralized traffic handling.

# **7. ACL, Load Balancer and DHCP**

Three more important concepts.

| Term | Full form                           | Simple meaning                                   |
| ---- | ----------------------------------- | ------------------------------------------------ |
| ACL  | Access Control List                 | Controls which traffic is allowed or blocked     |
| LB   | Load Balancer                       | Distributes traffic across multiple backend pods |
| DHCP | Dynamic Host Configuration Protocol | Automatically assigns IP configuration           |

Let's understand with examples.

**ACL:**

Suppose you have:

- Frontend Pod
- Backend Pod
- Database Pod

You want Frontend to communicate with Backend, but only Backend should communicate with Database.

ACL rules control this traffic.

In Kubernetes, network policies are implemented using OVN ACLs.

**Load Balancer:**

Suppose 1,000 users access your application.

You have three backend pods.

A load balancer distributes incoming requests across these pods.

**DHCP:**

When a pod or network interface requires IP configuration, DHCP can provide the necessary IP information.

Think of it as automatic IP allocation rather than manually assigning IPs.

# **8. Integrating OVN with OpenShift – How does it actually work?**

Now we are connecting everything together.

This is where OVN-Kubernetes comes in.

OVN is the underlying virtual networking technology. OVN-Kubernetes is the networking implementation that integrates OVN with Kubernetes and OpenShift.

OVN-Kubernetes watches Kubernetes API objects and translates them into OVN logical networking constructs.

For example, when you create a Kubernetes Service, OVN-Kubernetes configures the corresponding OVN load-balancing behaviour.

Let's understand the cluster topology.

## **A. Central Cluster Router**

OVN-Kubernetes creates one central distributed cluster router named:

`ovn_cluster_router`

Think of this as the main logical router of your cluster.

It helps connect the logical networks of individual nodes.

## **B. Per-node Logical Switches**

Suppose you have three worker nodes.

[Red Hat OpenShift 4.17: What you need to know](https://cxt.ebundletools.com/__ext__/images.openai.com/static-rsc-4/2W3iqkb6Fpfek2TIDfp56VtaTzXEixnCZ4T-zeK22G6cwq2PQ0LuqDBtCfXPPJGSJ3hI1PIkDWynPR2eFLHsTG0zR-HEbY8mOrw-1rUqHU0Fnxw3k9MKdkvk6znjdUNVElni20nYyC0JhnGOSyruH2ALIBx9nYBGI91wjKRiSoE?purpose=inline)

[redhat.com](https://www.redhat.com/en/blog/what-you-need-to-know-red-hat-openshift-417?utm_source=chatgpt.com)

OVN-Kubernetes creates separate logical switches for individual nodes.

For example:

| Node     | Logical switch | Example subnet |
| -------- | -------------- | -------------- |
| Worker 1 | Switch 1       | 10.128.0.0/23  |
| Worker 2 | Switch 2       | 10.128.2.0/23  |
| Worker 3 | Switch 3       | 10.128.4.0/23  |

These are illustrative subnets, not guaranteed assignments.

Each node has its own logical network for its local pods.

## **C. Pod Interfaces, LSP and veth pairs**

Now a pod needs to connect to the node's logical switch.

How?

Using:

- veth pair
- Logical Switch Port

What is a veth pair?

Imagine a virtual network cable.

A veth pair consists of two connected virtual Ethernet interfaces.

One end connects to the pod's network namespace, and the other end connects to the host's networking infrastructure.

[Kubernetes Networking: Part-I](https://cxt.ebundletools.com/__ext__/images.openai.com/static-rsc-4/sf4WKLiyt3eo4wkyIVM0Uyq9asVAxtSsXTeZwwaAKlDnBo6zMlujOsCBrupvGfc-lxoH7pfaemfgnV3oQ44-M9YYutMCZnNHAhOB9vDtu-D-bapuWxb4wOtYZcHy7C1jn5SkrnCii5_n0IHugeUP5c-I5g8JcBonyHO38UQLS0o?purpose=inline)

[linkedin.com](https://www.linkedin.com/pulse/kubernetes-networking-beginners-guide-swadhin-pattnaik-rg3tc?utm_source=chatgpt.com)

In simple language:

veth pair = Virtual cable connecting a pod to the host network.

## **D. Join Switch**

Now you have multiple per-node logical switches.

How will they connect to the central cluster router?

OVN-Kubernetes uses a logical join switch.

Think of it as a common connecting network between the per-node switches and the central cluster router.

## **E. Distributed Gateway Ports**

These ports provide the gateway functionality for traffic entering and leaving the cluster.

For example:

- Pod wants to access an external website.
- External client wants to access an application in OpenShift.

Gateway functionality handles the relevant NAT and load-balancing traffic paths.

## **F. Kubernetes Services and OVN Load Balancers**

Suppose you create a Kubernetes Service:

`my-service`

And it selects three backend pods.

OVN-Kubernetes maps the Service functionality to OVN load balancers so that traffic can be distributed to the correct backend endpoints.

## **G. Kubernetes Network Policies and OVN ACLs**

Suppose you create a NetworkPolicy that says:

"Only frontend pods can communicate with backend pods."

OVN-Kubernetes translates this policy into OVN ACL rules.

The ACLs enforce the traffic restrictions.

**This is a very important exam concept:**

| OpenShift / Kubernetes object | OVN implementation        |
| ----------------------------- | ------------------------- |
| Pod networking                | Logical switch ports      |
| Node networking               | Per-node logical switches |
| Cluster routing               | Logical router            |
| Services                      | OVN Load Balancers        |
| Network Policies              | OVN ACLs                  |
| External connectivity         | Gateway functionality     |

# **9. Practical Example – Creating OVN Topology**

Now let's understand the commands from your study material.

Important: Lab only

Do not execute these commands in a production OpenShift cluster. They create unmanaged logical networks that can conflict with the existing OVN-Kubernetes topology.

Our objective is simple:

We want to create two logical networks:

- Blue Network
- Red Network

And connect both through one logical router.

[OpenStack SDN With OVN (Part 1) - Build and Install | networkop](https://cxt.ebundletools.com/__ext__/images.openai.com/static-rsc-4/eQbgxaVLMlHY0wDVZSVndBDtOL-qRrGHGDPVb23KOvfFT-CRJ8u71qzTaqVJdl_k8kaXS8KypkxyiSZISVT5-3aItgALJVOJr9Rgqy41nQlYQt6UISEsNJ-t_A52_OsysV6haC55MNMa1a54NyQ4LO4hbBRzmdYD2NyUG7G62W8?purpose=inline)

[networkop.co.uk](https://networkop.co.uk/blog/2016/11/27/ovn-part1/?utm_source=chatgpt.com)

### **Step 1. Create Blue Logical Switch**

```bash
ovn-nbctl ls-add ls-blue
```

Meaning:

- `ovn-nbctl` = Command-line tool to manage OVN Northbound Database.
- `ls-add` = Add a logical switch.
- `ls-blue` = Name of the switch.

Hindi: Hum ek virtual switch bana rahe hain jiska naam ls-blue hai.

### **Step 2. Create Red Logical Switch**

```bash
ovn-nbctl ls-add ls-red
```

Same process, but this time we create the Red network.

### **Step 3. Create Logical Router**

```bash
ovn-nbctl lr-add lr-central
```

Meaning:

- `lr-add` = Add a logical router.
- `lr-central` = Router name.

Now we have:

- Blue switch.
- Red switch.
- Central router.

But they are not yet connected.

### **Step 4. Create Router Port for Blue Network**

```bash
ovn-nbctl lrp-add lr-central lrp-blue \
00:00:00:00:00:01 192.168.1.1/24
```

Let's break this command:

| Part                | Meaning                 |
| ------------------- | ----------------------- |
| `lrp-add`           | Add logical router port |
| `lr-central`        | Router name             |
| `lrp-blue`          | Router port name        |
| `00:00:00:00:00:01` | MAC address             |
| `192.168.1.1/24`    | Router interface IP     |

In simple language:

We are creating an interface on our router that will connect to the Blue network.

### **Step 5. Create Logical Switch Port on Blue Switch**

```bash
ovn-nbctl lsp-add ls-blue lsp-blue-router
```

We create a port on the Blue logical switch.

### **Step 6. Set the Port Type to Router**

```bash
ovn-nbctl lsp-set-type \
lsp-blue-router router
```

Why?

Because this port is not connecting a normal pod or computer.

It connects to a router.

### **Step 7. Configure Router Addresses**

```bash
ovn-nbctl lsp-set-addresses \
lsp-blue-router router
```

This tells OVN to learn the corresponding router port's MAC and IP addresses for this connection.

### **Step 8. Link Switch Port to Router Port**

```bash
ovn-nbctl lsp-set-options \
lsp-blue-router router-port=lrp-blue
```

This is a very important command.

It establishes the relationship between:

- Blue logical switch port.
- Blue logical router port.

Now the Blue network is connected to the router.

### **Step 9–12. Repeat the Same for Red Network**

```bash
ovn-nbctl lrp-add lr-central lrp-red \
00:00:00:00:00:02 192.168.2.1/24

ovn-nbctl lsp-add ls-red lsp-red-router

ovn-nbctl lsp-set-type \
lsp-red-router router

ovn-nbctl lsp-set-addresses \
lsp-red-router router

ovn-nbctl lsp-set-options \
lsp-red-router router-port=lrp-red
```

Now both networks are connected to the central router.

Topology created

**What have we achieved?**

We have created two separate Layer 2 networks and connected them through a Layer 3 router.

Therefore, the router provides the logical path for communication between the two networks.

One technical clarification: This example demonstrates the logical topology. Actual end-to-end communication also requires appropriate endpoint ports, addresses and routing configuration.

# **10. Most Important Exam Revision**

Let's revise everything in a quick table.

| Concept                  | Remember it as                               |
| ------------------------ | -------------------------------------------- |
| OVN                      | Logical network management                   |
| OVS                      | Virtual switch that forwards packets         |
| OpenFlow                 | Rules for packet forwarding                  |
| Underlay                 | Physical network                             |
| Overlay                  | Virtual network                              |
| Control Plane            | Brain – decides                              |
| Data Plane               | Executes – forwards                          |
| NBDB                     | Stores high-level logical configuration      |
| ovn-northd               | Translates NBDB configuration                |
| SBDB                     | Stores runtime state and flow information    |
| ovn-controller           | Runs on each node                            |
| Logical Switch           | L2 network                                   |
| Logical Switch Port      | Connects endpoints to switches               |
| Localnet Port            | Connects logical network to physical network |
| Logical Router           | L3 routing                                   |
| Logical Router Port      | Router interface                             |
| Distributed Gateway Port | Gateway functionality                        |
| ACL                      | Traffic access control                       |
| DHCP                     | IP configuration                             |
| Load Balancer            | Distributes traffic                          |

## **11. Test Your Understanding – DO282 Style**

Let's check whether you have understood the topic. Try answering these questions without looking at the notes.

**OVN Knowledge Check**

0/8 answered

**Q1. Which component stores high-level logical network configuration?**

SBDB

NBDB

OVS

ovn-controller

**Q2. Which component translates NBDB configuration into logical flows?**

ovn-controller

OVS

ovn-northd

DHCP

**Q3. Which component runs on every cluster node?**

ovn-northd

ovn-controller

NBDB

CMS

**Q4. What is the purpose of a Logical Router?**

Connect different IP networks

Assign pod names

Store Kubernetes secrets

Create physical cables

**Q5. Kubernetes Network Policies map to which OVN construct?**

DHCP

Logical Switch

ACL

Localnet Port

**Q6. Which technology is responsible for actual packet forwarding?**

OVS

NBDB

CMS

ovn-northd

**Q7. What does a veth pair provide?**

A virtual connection between pod and host networking

A physical router

A DHCP server

A load balancer

**Q8. What is the purpose of a Localnet Port?**

Connect two pods

Connect logical network to physical network

Store logical flows

Assign MAC addresses to nodes

Check my answers

## **12. What I want you to remember from this entire chapter**

If you remember only one thing, remember this:

**OVN is the intelligence behind the logical networking of OpenShift.**

It creates logical switches, routers and ports. It maintains the network configuration through databases. It uses ovn-northd to translate configuration, SBDB to distribute the necessary state, ovn-controller to configure each node, and OVS to forward actual packets.

The entire concept can be summarized in one Hindi sentence:

"OpenShift mein OVN ek virtual network banata hai, us network ke rules centrally manage karta hai, aur har worker node par OVS ki madad se actual network traffic ko control karta hai."

**My teaching recommendation:** Before moving to the next DO282 chapter, make sure you can explain these three things without notes:

1. Difference between Underlay and Overlay.
2. Difference between NBDB, ovn-northd, SBDB and ovn-controller.
3. Difference between Logical Switch, Logical Router, LSP and LRP.

Once these three concepts are clear, OVN architecture becomes much easier to understand.
