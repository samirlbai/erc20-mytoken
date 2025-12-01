// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

// On est obligé d'implémenter toutes ces fonctions dans notre contrat.
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address recipient, uint256 amount)
        external
        returns (bool);
    function allowance(address owner, address spender)
        external
        view
        returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address sender, address recipient, uint256 amount)
        external
        returns (bool);
}

// Notre contrat de token qui respecte l'interface ci-dessus.
contract MyToken is IERC20 {
    // Nom du token (ex: "MyToken")
    string public name = "MyToken";

    // Symbole court (ex: "MTK" comme "ETH" pour ether)
    string public symbol = "MTK";

    // Nombre de décimales (standard ERC20 = 18)
    uint8 public decimals = 18;

    // Quantité totale de tokens en circulation
    uint256 private _totalSupply;

    // balanceOf[adresse] = nombre de tokens détenus par cette adresse
    mapping(address => uint256) public balanceOf;

    // allowance[owner][spender] = combien "spender" peut dépenser pour "owner"
    mapping(address => mapping(address => uint256)) public allowance;

    // Constructeur : appelé une seule fois au déploiement
    constructor() {
        // On crée 1 000 000 de tokens avec 18 décimales
        uint256 initialSupply = 1_000_000 * (10 ** uint256(decimals));

        // On met à jour le totalSupply
        _totalSupply = initialSupply;

        // Tous les tokens vont à l'adresse qui déploie le contrat (msg.sender)
        balanceOf[msg.sender] = initialSupply;
    }

    // Renvoie la quantité totale de tokens créés
    function totalSupply() external view override returns (uint256) {
        return _totalSupply;
    }

    // Transfert direct : l'appelant envoie "amount" à "recipient"
    function transfer(address recipient, uint256 amount)
        external
        override
        returns (bool)
    {
        // Sécurité : on interdit d'envoyer depuis ou vers l'adresse zéro
        require(msg.sender != address(0), "from zero");
        require(recipient != address(0), "to zero");

        // Vérifie que l'émetteur a assez de tokens
        require(balanceOf[msg.sender] >= amount, "balance");

        // On débite l'émetteur...
        balanceOf[msg.sender] -= amount;

        // ...et on crédite le destinataire
        balanceOf[recipient] += amount;

        return true;
    }

    // Donne une autorisation à "spender" de dépenser "amount" tokens de msg.sender
    function approve(address spender, uint256 amount)
        external
        override
        returns (bool)
    {
        // On interdit d'approuver l'adresse zéro
        require(spender != address(0), "spender zero");

        // On enregistre l'allowance dans le mapping
        allowance[msg.sender][spender] = amount;

        return true;
    }

    // Permet à msg.sender (le spender) de transférer des tokens
    // depuis "sender" vers "recipient", en utilisant l'allowance.
    function transferFrom(address sender, address recipient, uint256 amount)
        external
        override
        returns (bool)
    {
        // Sécurité : toujours éviter l'adresse zéro
        require(sender != address(0), "from zero");
        require(recipient != address(0), "to zero");

        // Vérifie que le compte "sender" a assez de tokens
        require(balanceOf[sender] >= amount, "balance");

        // Vérifie que msg.sender a une allowance suffisante
        require(allowance[sender][msg.sender] >= amount, "allowance");

        // On débite le solde de "sender"
        balanceOf[sender] -= amount;

        // On crédite le solde de "recipient"
        balanceOf[recipient] += amount;

        // On diminue l'allowance puisqu'on l'utilise
        allowance[sender][msg.sender] -= amount;

        return true;
    }
}
