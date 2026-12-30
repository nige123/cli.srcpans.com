# Copyright Nige Ltd. Author: Nigel Hamilton.
sub run($address) {
    $address ~~ / ^ $<scheme>=[<[a..z]>+] '://' $<host>=[<-[/:?#\s]>+] [':' $<port>=[\d+]]?
        $<path>=[<-[?#\s]>*] ['?' $<query>=[<-[#\s]>*]]? ['#' $<fragment>=[\S*]]? $ /
        or die 'INVALID_ADDRESS: that is not a web address';
    <scheme host port path query fragment>.map({ $_ => ($/{$_} // '').Str }).Hash;
}
