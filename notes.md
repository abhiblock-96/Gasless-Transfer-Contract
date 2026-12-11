<pre>
{
    from: max,
    to: joe,
    amount: 1 ether,
    nonce: 2,
    deadline: 1 hour
}</pre>
<pre>
{
    name: FomoBlock,
    version: 2,
    chainId: 1,
    verifyingContract: 0x5abcca16a58254245bc3afc4317fbdb1d0523e91
}</pre>

`Message Field`
<pre>
from: the approver who wants to approve someone (owner or sender).
to: the spender who gets approve(spender or receiver).
amount: the value sender wanted to transfer.
nonce: a number used once that uniquely identifies an ordrer of transaction.
deadline: the time till signature is accepted or valud.
</pre>

`Domain Selector`
<pre>
name: identifies the application or protocol requesting the signature.
version: identifies the signing-domain version of your application.
chainId: identifies the chain contract deployed on.
verifyingContract: identifies the protocol or application contract address.
</pre>


`Why nonce and deadline are at message authorization`
nonce and deadline helps with replay protection and timestamp till authorization is valid.